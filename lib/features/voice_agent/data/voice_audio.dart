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

/// Plays the model's 24kHz PCM16 audio. Chunks are queued in order; [reset]
/// drops the queue on an interruption, matching the prototype's
/// `nextPlayTime` reset.
///
/// flutter_pcm_sound ships Android, iOS and macOS implementations only. On
/// Linux the voice goes through libpulse-simple (same path as the sound
/// effects, streaming mode, PulseAudio or PipeWire). On Windows there is no
/// playback: the setup call is caught, logged once, and [feed] becomes a
/// no-op instead of throwing on every chunk.
class PcmPlayer {
  PcmPlayer({this.sampleRate = 24000});
  final int sampleRate;
  bool _ready = false;
  bool _unsupported = false;
  PulsePlayer? _pulse;

  Future<void> ensureReady() async {
    if (_ready || _unsupported) return;
    if (!kIsWeb && isLinuxHost) {
      final p = _pulse ??= PulsePlayer(sampleRate: sampleRate, streaming: true);
      if (await p.ensureStarted()) {
        _ready = true;
      } else {
        _unsupported = true;
      }
      return;
    }
    try {
      await FlutterPcmSound.setup(sampleRate: sampleRate, channelCount: 1);
      FlutterPcmSound.start();
      _ready = true;
    } catch (e) {
      _unsupported = true;
      debugPrint('Voice audio output unavailable on this platform: $e');
    }
  }

  Future<void> feed(Uint8List pcm16) async {
    if (pcm16.isEmpty) return;
    await ensureReady();
    if (!_ready) return;
    final pulse = _pulse;
    if (pulse != null) {
      pulse.play(pcm16, sampleRate);
      return;
    }
    // ByteData view over the same bytes (little endian PCM16).
    final data = ByteData.view(pcm16.buffer, pcm16.offsetInBytes, pcm16.length);
    await FlutterPcmSound.feed(PcmArrayInt16(bytes: data));
  }

  Future<void> reset() async {
    if (!_ready) return;
    if (_pulse != null) {
      _pulse!.flush();
      return;
    }
    await FlutterPcmSound.release();
    _ready = false;
  }

  Future<void> dispose() async {
    if (_pulse != null) {
      await _pulse!.dispose();
      _pulse = null;
    } else if (_ready) {
      await FlutterPcmSound.release();
    }
    _ready = false;
  }
}
