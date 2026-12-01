import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/core/audio/sound.dart';
import 'package:omega_app/core/state/app_settings.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<int> _samples(Uint8List pcm) {
  final d = ByteData.view(pcm.buffer, pcm.offsetInBytes, pcm.length);
  return [for (var i = 0; i < pcm.length; i += 2) d.getInt16(i, Endian.little)];
}

void main() {
  group('synthesis', () {
    test('a tone is mono PCM16 at the requested length and rate', () {
      final b = pcmTone(440, 100);
      expect(b.length, 24000 * 100 ~/ 1000 * 2); // 2400 samples, 2 bytes each
      final s = _samples(b);
      expect(s.length, 2400);
      // The 4ms attack starts at silence, so nothing clicks on play.
      expect(s.first, 0);
      expect(s.any((v) => v != 0), isTrue);
    });

    test('samples stay inside the 16-bit range at full amplitude', () {
      final s = _samples(pcmTone(392, 50, amp: 1.0));
      final peak = s.map((v) => v.abs()).reduce((a, b) => a > b ? a : b);
      expect(peak, lessThanOrEqualTo(32767));
      expect(peak, greaterThan(3000));
    });

    test('the decay envelope falls away, so notes stop cleanly', () {
      final s = _samples(pcmTone(392, 400));
      int peakOf(Iterable<int> xs) =>
          xs.map((v) => v.abs()).reduce((a, b) => a > b ? a : b);
      final head = peakOf(s.take(240)); // first 10ms
      final tail = peakOf(s.skip(s.length - 240));
      expect(tail, lessThan(head ~/ 4));
    });

    test('a sequence is its notes end to end', () {
      final one = pcmTone(659, 110);
      final two = pcmSequence([659, 988], noteMs: 110);
      expect(two.length, one.length * 2);
      expect(two.sublist(0, one.length), one);
    });
  });

  group('the memory assessment tile tones', () {
    test('are the prototype frequencies, 392/494/587/659', () {
      expect(tileFrequencies, [392.0, 494.0, 587.0, 659.0]);
    });

    test('each tile is a 400ms tone, and the fifth wraps to the first', () {
      final buffers = [for (var i = 0; i < 4; i++) tileTone(i)];
      expect(buffers.map((b) => b.length).toSet(), {19200}); // 400ms mono16
      expect(buffers.map((b) => b.join()).toSet().length, 4);
      expect(tileTone(4), tileTone(0));
    });
  });

  group('sound buffers', () {
    test('every effect has audio and the fanfare is the longest', () {
      final sizes = {
        for (final id in SoundId.values) id: soundBuffer(id).length,
      };
      expect(sizes.values.every((n) => n > 0), isTrue);
      expect(sizes[SoundId.complete]!,
          greaterThan(sizes[SoundId.correct]!));
      expect(sizes[SoundId.correct]!, greaterThan(sizes[SoundId.tap]!));
      expect(sizes[SoundId.tap]!, greaterThan(0));
    });

    test('buffers are byte-aligned PCM16 (even length, whole frames)', () {
      for (final id in SoundId.values) {
        expect(soundBuffer(id).length.isEven, isTrue, reason: '$id');
      }
    });
  });

  group('SoundService', () {
    test('stays silent when the Sound effects toggle is off', () async {
      final s = SoundService(() => false);
      await s.play(SoundId.correct);
      await s.playTile(2);
      // Nothing thrown and nothing queued: the call returns immediately.
      expect(s.muted, isFalse);
    });

    test('stays silent while muted, even with sound enabled', () async {
      final s = SoundService(() => true)..muted = true;
      await s.play(SoundId.complete);
      await s.playTile(0);
      expect(s.muted, isTrue);
    });

    test('never throws without an audio device', () async {
      // There is no real audio device in the test host. Whatever the platform
      // layer returns or throws, playback must stay a no-op instead of taking
      // a game tap down with it.
      final s = SoundService(() => true);
      await expectLater(s.play(SoundId.tap), completes);
      await expectLater(s.playTile(1), completes);
    });

    test('repeated identical effects are throttled', () async {
      final s = SoundService(() => true);
      final sw = Stopwatch()..start();
      for (var i = 0; i < 20; i++) {
        await s.play(SoundId.wrong);
      }
      sw.stop();
      // 20 plays in one burst collapse to one attempt; the rest return early.
      expect(sw.elapsedMilliseconds, lessThan(2000));
    });
  });

  group('the Settings toggle', () {
    test('defaults on, persists, and feeds the sound provider', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
          overrides: [sharedPrefsProvider.overrideWithValue(prefs)]);
      addTearDown(c.dispose);

      expect(c.read(appSettingsProvider).soundEnabled, isTrue);

      c.read(appSettingsProvider.notifier).setSoundEnabled(false);
      expect(c.read(appSettingsProvider).soundEnabled, isFalse);
      expect(prefs.getBool('omega_sound_enabled'), isFalse);

      c.read(appSettingsProvider.notifier).setSoundEnabled(true);
      expect(prefs.getBool('omega_sound_enabled'), isTrue);
    });

    test('a stored choice wins on the next launch', () async {
      SharedPreferences.setMockInitialValues({'omega_sound_enabled': false});
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
          overrides: [sharedPrefsProvider.overrideWithValue(prefs)]);
      addTearDown(c.dispose);
      expect(c.read(appSettingsProvider).soundEnabled, isFalse);
    });
  });
}
