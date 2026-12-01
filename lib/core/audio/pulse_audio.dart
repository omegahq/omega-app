import 'dart:async';
import 'dart:ffi' as ffi;
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart' show debugPrint;

/// Playback of raw PCM16 on desktop Linux through libpulse-simple.
///
/// The plugin the voice session uses, flutter_pcm_sound, ships Android, iOS
/// and macOS implementations only. On Linux its setup call throws, so every
/// effect was silently dropped and nothing was audible anywhere.
///
/// libpulse's simple API is present on any desktop Linux running PulseAudio
/// or PipeWire (pipewire-pulse exports the same ABI), needs no development
/// headers and adds no native build step, so it is a smaller and safer
/// dependency than an audio plugin with a C++ build.
///
/// All work happens on a background isolate with one long lived stream, so a
/// blocking write never touches the UI thread and short effects play in
/// order instead of cutting each other off.
class PulsePlayer {
  PulsePlayer({this.sampleRate = 24000}) {
    _rx.listen(_onMessage);
  }

  /// The rate the stream is opened at. Effects are synthesized at 24000, so a
  /// stream is ready before the first tap.
  final int sampleRate;

  final ReceivePort _rx = ReceivePort();
  Isolate? _isolate;
  SendPort? _tx;
  Completer<bool>? _ready;
  bool _broken = false;
  int _queued = 0;

  /// Why playback is unavailable, when it is.
  String? lastError;

  bool get isBroken => _broken;

  /// Whether a stream is open and effects can be queued.
  bool get isRunning => _tx != null && !_broken;

  void _onMessage(Object? message) {
    if (message is SendPort) {
      _tx = message;
      return;
    }
    if (message is! List || message.isEmpty) return;
    switch (message[0]) {
      case 'ready':
        _ready?.complete(true);
      case 'done':
        if (_queued > 0) _queued--;
      case 'failed':
        lastError = message.length > 1 ? '${message[1]}' : 'unknown error';
        _broken = true;
        final pending = _ready;
        if (pending != null && !pending.isCompleted) pending.complete(false);
    }
  }

  /// Starts the isolate and opens the stream. Returns false when this machine
  /// has no reachable sound server, which is not an error worth throwing.
  Future<bool> ensureStarted() async {
    if (isRunning) return true;
    if (_broken) return false;
    final pending = _ready;
    if (pending != null) return pending.future;
    final completer = Completer<bool>();
    _ready = completer;
    try {
      _isolate ??=
          await Isolate.spawn(_pulseWorker, [_rx.sendPort, sampleRate]);
    } catch (e) {
      lastError = '$e';
      _broken = true;
      _ready = null;
      return false;
    }
    final ok = await completer.future.timeout(
      const Duration(seconds: 3),
      onTimeout: () {
        lastError = 'timed out opening the sound server';
        _broken = true;
        return false;
      },
    );
    _ready = null;
    if (!ok) debugPrint('Omega sound effects disabled: ${lastError ?? 'no audio'}');
    return ok;
  }

  /// Queues one buffer. Dropped when a backlog builds up, so a fast game
  /// cannot leave a trail of stale tones.
  void play(Uint8List pcm16, int sampleRate) {
    final tx = _tx;
    if (tx == null || _broken || pcm16.isEmpty) return;
    if (_queued >= 3) return;
    _queued++;
    tx.send([sampleRate, TransferableTypedData.fromList([pcm16])]);
  }

  Future<void> dispose() async {
    _tx?.send('stop');
    _isolate?.kill(priority: Isolate.beforeNextEvent);
    _isolate = null;
    _tx = null;
    _rx.close();
  }
}

/// What a libpulse error code means, for the one log line the app prints when
/// audio cannot start. Distinguishing "no library" from "no server" is the
/// difference between a build environment problem and an audio problem.
String pulseErrorMeaning(int code) => switch (code) {
      0 => 'ok',
      1 => 'permission denied by the sound server',
      3 => 'invalid argument',
      6 => 'no sound server reachable (connection refused)',
      8 => 'the sound server timed out',
      13 => 'the server address is invalid (check PULSE_SERVER)',
      25 => 'input/output error',
      _ => 'unknown error',
    };

/// Appended to the "library not found" message. NixOS does not put libraries
/// on the dlopen path unless the dev shell exports them.
const pulseLibraryHint =
    r' (on NixOS, dlopen does not see libraries from your dev shell: add '
    r'pkgs.pulseaudio to LD_LIBRARY_PATH, e.g. '
    r'LD_LIBRARY_PATH=${lib.makeLibraryPath [pkgs.pulseaudio]} in mkShell)';

/// The pa_sample_spec the stream is opened with: 16 bit little endian PCM,
/// `rate` frames per second, `channels` interleaved channels.
///
/// The C struct is { int32 format; uint32 rate; uint8 channels; } which the
/// ABI pads to 12 bytes.
Uint8List pulseSampleSpec(int rate, int channels) {
  final spec = ByteData(12);
  spec.setInt32(0, PulseLib.formatS16LE, Endian.host);
  spec.setUint32(4, rate, Endian.host);
  spec.setUint8(8, channels);
  return spec.buffer.asUint8List();
}

/// The pa_buffer_attr the stream is opened with, tuned for short effects.
///
/// The C struct is five uint32 fields (20 bytes): maxlength, tlength,
/// prebuf, minreq, fragsize. A small target length keeps latency low and
/// prebuf 0 disables pre-buffering, without which a 400ms tone can sit in the
/// buffer before it is heard. (uint32)-1 means "use the default".
Uint8List pulseBufferAttr({int tlengthMs = 100, int rate = 24000}) {
  final attr = ByteData(20);
  const unset = 0xFFFFFFFF;
  attr.setUint32(0, unset, Endian.host); // maxlength
  attr.setUint32(4, (rate * 2 * tlengthMs / 1000).round(), Endian.host);
  attr.setUint32(8, 0, Endian.host); // prebuf: start immediately
  attr.setUint32(12, unset, Endian.host); // minreq
  attr.setUint32(16, unset, Endian.host); // fragsize
  return attr.buffer.asUint8List();
}

/// Isolate entry point. Owns the stream for its lifetime.
void _pulseWorker(Object? args) {
  final list = args as List;
  final toMain = list[0] as SendPort;
  final initialRate = list[1] as int;
  final rx = ReceivePort();
  toMain.send(rx.sendPort);

  final lib = PulseLib.open();
  if (lib == null) {
    toMain.send(['failed', 'libpulse-simple.so.0 not found$pulseLibraryHint']);
    rx.close();
    return;
  }

  ffi.Pointer<ffi.Void>? stream;
  var streamRate = 0;
  var failed = false;

  // Open the stream now, not on the first sound, so a machine with no sound
  // server says so once instead of swallowing every effect.
  stream = lib.openStream(initialRate, 1);
  if (stream == null) {
    toMain.send(['failed', lib.lastError ?? 'cannot open a playback stream']);
    rx.close();
    return;
  }
  streamRate = initialRate;
  toMain.send(['ready']);

  void fail(String why) {
    failed = true;
    toMain.send(['failed', why]);
  }

  rx.listen((message) {
    if (message == 'stop') {
      if (stream != null) lib.free(stream!);
      stream = null;
      rx.close();
      return;
    }
    if (message is! List || message.length < 2) return;
    final sampleRate = message[0] as int;
    final data = (message[1] as TransferableTypedData).materialize().asUint8List();
    if (failed) return;

    if (streamRate != sampleRate) {
      lib.free(stream!);
      stream = lib.openStream(sampleRate, 1);
      streamRate = sampleRate;
      if (stream == null) {
        fail(lib.lastError ?? 'cannot open a playback stream');
        return;
      }
    }
    if (!lib.write(stream!, data)) {
      fail(lib.lastError ?? 'write failed');
      return;
    }
    // Wait for the tone to finish before taking the next one, so effects
    // queue in order instead of overlapping.
    lib.drain(stream!);
    toMain.send(['done']);
  });
}

/// Thin binding over the four libpulse-simple entry points this needs.
class PulseLib {
  PulseLib(this._lib);

  /// pa_sample_format_t: PA_SAMPLE_S16LE.
  static const formatS16LE = 3;

  /// pa_stream_direction_t: PA_STREAM_PLAYBACK.
  static const directionPlayback = 1;

  final ffi.DynamicLibrary _lib;
  String? lastError;

  static const _names = ['libpulse-simple.so.0', 'libpulse-simple.so'];

  static PulseLib? open() {
    for (final name in _names) {
      try {
        return PulseLib(ffi.DynamicLibrary.open(name));
      } catch (_) {
        // Try the next soname.
      }
    }
    return null;
  }

  late final _new = _lib.lookupFunction<_NewNative, _NewDart>('pa_simple_new');
  late final _write =
      _lib.lookupFunction<_WriteNative, _WriteDart>('pa_simple_write');
  late final _drain =
      _lib.lookupFunction<_DrainNative, _DrainDart>('pa_simple_drain');
  late final _free = _lib.lookupFunction<_FreeNative, _FreeDart>('pa_simple_free');

  /// pa_simple_new(server, name, dir, dev, streamName, &spec, map, attr, &error)
  ffi.Pointer<ffi.Void>? openStream(int rate, int channels) {
    final name = 'Omega'.toNativeUtf8().cast<ffi.Char>();
    final streamName = 'Omega sound effects'.toNativeUtf8().cast<ffi.Char>();
    final spec = malloc.allocate<ffi.Uint8>(12);
    spec.asTypedList(12).setAll(0, pulseSampleSpec(rate, channels));
    final attr = malloc.allocate<ffi.Uint8>(20);
    attr.asTypedList(20).setAll(0, pulseBufferAttr(rate: rate));
    final error = malloc.allocate<ffi.Int32>(1);
    try {
      final handle = _new(
        ffi.nullptr, name, directionPlayback, ffi.nullptr, streamName,
        spec, ffi.nullptr, attr.cast<ffi.Void>(), error,
      );
      if (handle == ffi.nullptr) {
        final code = error.value;
        lastError = '${pulseErrorMeaning(code)} (pa_simple_new code $code)';
        return null;
      }
      return handle;
    } catch (e) {
      lastError = '$e';
      return null;
    } finally {
      malloc.free(name);
      malloc.free(streamName);
      malloc.free(spec);
      malloc.free(attr);
      malloc.free(error);
    }
  }

  bool write(ffi.Pointer<ffi.Void> stream, Uint8List pcm16) {
    final buffer = malloc.allocate<ffi.Uint8>(pcm16.length);
    buffer.asTypedList(pcm16.length).setAll(0, pcm16);
    final error = malloc.allocate<ffi.Int32>(1);
    try {
      final rc = _write(stream, buffer, pcm16.length, error);
      if (rc != 0) {
        final code = error.value;
        lastError = 'playback failed: ${pulseErrorMeaning(code)} '
            '(pa_simple_write code $code)';
        return false;
      }
      return true;
    } finally {
      malloc.free(buffer);
      malloc.free(error);
    }
  }

  void drain(ffi.Pointer<ffi.Void> stream) {
    final error = malloc.allocate<ffi.Int32>(1);
    try {
      _drain(stream, error);
    } finally {
      malloc.free(error);
    }
  }

  void free(ffi.Pointer<ffi.Void> stream) => _free(stream);
}

typedef _NewNative = ffi.Pointer<ffi.Void> Function(
  ffi.Pointer<ffi.Char>,
  ffi.Pointer<ffi.Char>,
  ffi.Int32,
  ffi.Pointer<ffi.Char>,
  ffi.Pointer<ffi.Char>,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<ffi.Int32>,
);
typedef _NewDart = ffi.Pointer<ffi.Void> Function(
  ffi.Pointer<ffi.Char>,
  ffi.Pointer<ffi.Char>,
  int,
  ffi.Pointer<ffi.Char>,
  ffi.Pointer<ffi.Char>,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<ffi.Int32>,
);

typedef _WriteNative = ffi.Int32 Function(
    ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Uint8>, ffi.Size, ffi.Pointer<ffi.Int32>);
typedef _WriteDart = int Function(
    ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Uint8>, int, ffi.Pointer<ffi.Int32>);

typedef _DrainNative = ffi.Int32 Function(
    ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Int32>);
typedef _DrainDart = int Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Int32>);

typedef _FreeNative = ffi.Void Function(ffi.Pointer<ffi.Void>);
typedef _FreeDart = void Function(ffi.Pointer<ffi.Void>);
