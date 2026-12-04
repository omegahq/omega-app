import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/core/audio/pulse_audio_io.dart';

void main() {
  test('streaming player is inert before it is started', () {
    final p = PulsePlayer(streaming: true);
    expect(p.streaming, isTrue);
    p.play(Uint8List(480), 24000);
    p.flush();
    expect(p.isRunning, isFalse);
    expect(p.isBroken, isFalse);
  });

  test('voice stream uses a longer target buffer than effects', () {
    final fx = pulseBufferAttr(rate: 24000)
        .buffer
        .asByteData()
        .getUint32(4, Endian.host);
    final voice = pulseBufferAttr(rate: 24000, tlengthMs: 200)
        .buffer
        .asByteData()
        .getUint32(4, Endian.host);
    expect(voice, greaterThan(fx));
  });

  test('voice output on Linux goes through the pulse player', () {
    final src = File('lib/features/voice_agent/data/voice_audio.dart')
        .readAsStringSync();
    expect(
        src, contains('PulsePlayer(sampleRate: sampleRate, streaming: true)'));
    expect(src, contains('_pulse.flush()'));
    expect(src, contains('isLinuxHost) ? _PulseSink(sampleRate)'));
  });

  test('signup screen hides the back arrow', () {
    final src = File('lib/features/auth/presentation/signup_screen.dart')
        .readAsStringSync();
    expect(src, contains('OmegaTopBar(showBack: false, showLang: true)'));
  });
}
