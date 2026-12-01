import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_pcm_sound/flutter_pcm_sound.dart';
import 'package:record/record.dart';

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
class PcmPlayer {
  PcmPlayer({this.sampleRate = 24000});
  final int sampleRate;
  bool _ready = false;

  Future<void> ensureReady() async {
    if (_ready) return;
    await FlutterPcmSound.setup(sampleRate: sampleRate, channelCount: 1);
    FlutterPcmSound.start();
    _ready = true;
  }

  Future<void> feed(Uint8List pcm16) async {
    if (pcm16.isEmpty) return;
    await ensureReady();
    // ByteData view over the same bytes (little endian PCM16).
    final data = ByteData.view(pcm16.buffer, pcm16.offsetInBytes, pcm16.length);
    await FlutterPcmSound.feed(PcmArrayInt16(bytes: data));
  }

  Future<void> reset() async {
    if (!_ready) return;
    await FlutterPcmSound.release();
    _ready = false;
  }

  Future<void> dispose() async {
    if (_ready) await FlutterPcmSound.release();
    _ready = false;
  }
}
