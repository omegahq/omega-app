import 'dart:typed_data';

/// Web (and any target without dart:ffi): no libpulse. Same surface as the
/// real player so callers compile unchanged. Callers only start it on Linux,
/// so on web it is never used; if it is, it reports itself unavailable.
class PulsePlayer {
  PulsePlayer({this.sampleRate = 24000, this.streaming = false});

  final int sampleRate;
  final bool streaming;

  String? lastError = 'libpulse is not available on this platform';

  bool get isBroken => true;
  bool get isRunning => false;

  Future<bool> ensureStarted() async => false;
  void play(Uint8List pcm16, int sampleRate) {}
  void flush() {}
  Future<void> dispose() async {}
}
