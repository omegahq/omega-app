// Linux PCM playback through libpulse (dart:ffi). The real player is only
// compiled where dart:ffi exists. On web the stub below is used, which is
// never started (callers only reach it on Linux) and does nothing.
export 'pulse_audio_stub.dart' if (dart.library.ffi) 'pulse_audio_io.dart';
