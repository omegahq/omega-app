import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter_pcm_sound/flutter_pcm_sound.dart';
import '../../../core/audio/pulse_audio.dart';
import 'package:record/record.dart';
import '../../../core/platform/device_files.dart';

/// Microphone capture as raw PCM16 mono, 16kHz (Gemini Live input format).
class MicCapture {
  MicCapture({this.sampleRate = 16000});
  final int sampleRate;
  final AudioRecorder _recorder = AudioRecorder();
  StreamSubscription<Uint8List>? _sub;

  Future<bool> hasPermission() => _recorder.hasPermission();

  /// Emits PCM16 little-endian chunks. Returns false when permission is
  /// missing or the platform recorder fails to start.
  Future<bool> start(void Function(Uint8List pcm16) onChunk) async {
    if (!await _recorder.hasPermission()) return false;
    final stream = await _recorder.startStream(RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: sampleRate,
      numChannels: 1,
      echoCancel: true,
      noiseSuppress: true,
      // Android: the voice-communication source routes through the phone's
      // voice DSP (AEC and noise suppression tuned for calls). AGC stays off:
      // it lifts quiet background noise along with speech.
      androidConfig: const AndroidRecordConfig(
        audioSource: AndroidAudioSource.voiceCommunication,
      ),
    ));
    _sub = stream.listen(onChunk);
    return true;
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    await _recorder.stop();
  }

  Future<void> dispose() async {
    await stop();
    await _recorder.dispose();
  }
}

/// Where decoded PCM ends up. A seam so the jitter buffer and the start-up
/// ordering can be tested without a sound device.
abstract class PcmSink {
  /// Opens the output. Returns false when the platform has no playback.
  Future<bool> start(int sampleRate);

  /// Queues PCM16 mono for playback, in call order.
  Future<void> write(Uint8List pcm16, int sampleRate);

  /// Drops everything queued.
  Future<void> flush();

  /// True when [flush] closes the output, so [start] must run again before
  /// the next [write].
  bool get reopensAfterFlush;

  Future<void> close();
}

/// flutter_pcm_sound: Android, iOS and macOS.
class _PluginSink implements PcmSink {
  bool _open = false;

  @override
  bool get reopensAfterFlush => true;

  @override
  Future<bool> start(int sampleRate) async {
    try {
      await FlutterPcmSound.setup(sampleRate: sampleRate, channelCount: 1);
      FlutterPcmSound.start();
      _open = true;
      return true;
    } catch (e) {
      debugPrint('Voice audio output unavailable on this platform: $e');
      return false;
    }
  }

  @override
  Future<void> write(Uint8List pcm16, int sampleRate) {
    // ByteData view over the same bytes (little endian PCM16).
    final data = ByteData.view(pcm16.buffer, pcm16.offsetInBytes, pcm16.length);
    return FlutterPcmSound.feed(PcmArrayInt16(bytes: data));
  }

  @override
  Future<void> flush() async {
    // The plugin has no flush. Releasing drops the queue; the next [start]
    // opens a new track.
    if (!_open) return;
    _open = false;
    await FlutterPcmSound.release();
  }

  @override
  Future<void> close() => flush();
}

/// libpulse-simple through [PulsePlayer]: Linux.
class _PulseSink implements PcmSink {
  _PulseSink(int sampleRate)
      : _pulse = PulsePlayer(sampleRate: sampleRate, streaming: true);
  final PulsePlayer _pulse;

  @override
  bool get reopensAfterFlush => false;

  @override
  Future<bool> start(int sampleRate) => _pulse.ensureStarted();

  @override
  Future<void> write(Uint8List pcm16, int sampleRate) async =>
      _pulse.play(pcm16, sampleRate);

  @override
  Future<void> flush() async => _pulse.flush();

  @override
  Future<void> close() => _pulse.dispose();
}

/// Plays the model's 24kHz PCM16 audio. Chunks are queued in order; [reset]
/// drops the queue on an interruption, matching the prototype's
/// `nextPlayTime` reset.
///
/// flutter_pcm_sound ships Android, iOS and macOS implementations only. On
/// Linux the voice goes through libpulse-simple (same path as the sound
/// effects, streaming mode, PulseAudio or PipeWire). On Windows there is no
/// playback: the setup call is caught, logged once, and [feed] becomes a
/// no-op instead of throwing on every chunk.
///
/// Two things keep the speech from stuttering:
/// * The output is opened once, even when the first chunks of a turn arrive
///   together. Opening it twice made the second open throw away what the
///   first chunks had already queued (Android's `setup` clears the queue).
/// * A small jitter buffer: when the output has run dry, the next chunks are
///   held until about [prebuffer] of audio is ready (or [maxHold] passes),
///   then written together. The Android track is opened at the smallest
///   buffer size the device allows, so without this a late network packet
///   is an audible gap.
class PcmPlayer {
  PcmPlayer({
    this.sampleRate = 24000,
    this.prebuffer = const Duration(milliseconds: 240),
    this.maxHold = const Duration(milliseconds: 400),
    PcmSink? sink,
  }) : _injected = sink;

  final int sampleRate;
  final Duration prebuffer;
  final Duration maxHold;
  final PcmSink? _injected;

  PcmSink? _sink;
  Future<void>? _starting;
  bool _ready = false;
  bool _unsupported = false;

  // Jitter buffer.
  final List<Uint8List> _held = [];
  int _heldBytes = 0;
  Timer? _holdTimer;
  // When the audio written so far will have finished playing.
  DateTime _playUntil = DateTime.fromMillisecondsSinceEpoch(0);
  // Bumped by reset and dispose, so a write already in flight is dropped.
  int _generation = 0;
  // True once something has been written since the last reset, so a reset
  // with nothing queued does not close and reopen the output for nothing.
  bool _wrote = false;
  // Writes go to the sink one after the other, in order.
  Future<void> _tail = Future.value();

  PcmSink _pickSink() =>
      _injected ??
      ((!kIsWeb && isLinuxHost) ? _PulseSink(sampleRate) : _PluginSink());

  /// Opens the output once. Concurrent callers share the same attempt.
  Future<void> ensureReady() {
    if (_ready || _unsupported) return Future.value();
    return _starting ??= () async {
      final sink = _sink ??= _pickSink();
      final ok = await sink.start(sampleRate);
      if (ok) {
        _ready = true;
      } else {
        _unsupported = true;
      }
      _starting = null;
    }();
  }

  int get _bytesPerSecond => sampleRate * 2;

  Duration _lengthOf(int bytes) =>
      Duration(microseconds: bytes * 1000000 ~/ _bytesPerSecond);

  Future<void> feed(Uint8List pcm16) async {
    if (pcm16.isEmpty) return;
    final gen = _generation;
    await ensureReady();
    if (!_ready || gen != _generation) return;
    final running = _playUntil.isAfter(DateTime.now());
    if (running && _held.isEmpty) {
      _write(pcm16, gen);
      return;
    }
    // Output is dry (or already collecting): hold until there is a cushion.
    _held.add(pcm16);
    _heldBytes += pcm16.length;
    if (_lengthOf(_heldBytes) >= prebuffer) {
      _release(gen);
    } else {
      _holdTimer ??= Timer(maxHold, () => _release(_generation));
    }
  }

  void _release(int gen) {
    _holdTimer?.cancel();
    _holdTimer = null;
    if (gen != _generation) return;
    final chunks = List<Uint8List>.of(_held);
    _held.clear();
    _heldBytes = 0;
    for (final c in chunks) {
      _write(c, gen);
    }
  }

  void _write(Uint8List pcm16, int gen) {
    final now = DateTime.now();
    final start = _playUntil.isAfter(now) ? _playUntil : now;
    _playUntil = start.add(_lengthOf(pcm16.length));
    _wrote = true;
    _tail = _tail.then((_) async {
      if (gen != _generation) return;
      try {
        await _sink!.write(pcm16, sampleRate);
      } catch (e) {
        debugPrint('Voice audio write failed: $e');
      }
    });
  }

  Future<void> reset() async {
    _generation++;
    _holdTimer?.cancel();
    _holdTimer = null;
    _held.clear();
    _heldBytes = 0;
    _playUntil = DateTime.fromMillisecondsSinceEpoch(0);
    final sink = _sink;
    final dirty = _wrote;
    _wrote = false;
    if (sink == null || !_ready || !dirty) return;
    final prior = _tail;
    if (!sink.reopensAfterFlush) {
      await prior;
      await sink.flush();
      return;
    }
    // The track is closed and reopened. New chunks wait on that through
    // [ensureReady], so none is written into the track being released.
    _ready = false;
    final done = () async {
      await prior;
      await sink.flush();
      final ok = await sink.start(sampleRate);
      if (!ok) _unsupported = true;
      _ready = ok;
      _starting = null;
    }();
    _starting = done;
    await done;
  }

  Future<void> dispose() async {
    _generation++;
    _holdTimer?.cancel();
    _holdTimer = null;
    _held.clear();
    _heldBytes = 0;
    final sink = _sink;
    _sink = null;
    if (sink != null) await sink.close();
    _ready = false;
    _starting = null;
  }
}
