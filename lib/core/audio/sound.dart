import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_pcm_sound/flutter_pcm_sound.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_settings.dart';

/// Sound effects for assessments and games.
///
/// The prototype only ever made one sound: `playTone(freq)` in
/// assessment-memory.html, a 400ms sine with an exponential decay, played
/// when a tile lights up, using FREQS = [392, 494, 587, 659]. Everything here
/// is synthesized at runtime into PCM16, so there are no audio assets to
/// bundle and nothing to download. The same tones extend to the rest of the
/// app (correct/wrong feedback, countdown tick, session fanfare).
enum SoundId { tap, correct, wrong, tick, complete }

/// Tile frequencies of the memory assessment, in the prototype's order.
const tileFrequencies = [392.0, 494.0, 587.0, 659.0];

/// A 400ms sine with exponential decay, exactly the prototype's playTone.
Uint8List tileTone(int index) =>
    pcmTone(tileFrequencies[index % tileFrequencies.length], 400);

/// One sine note with an exponential decay envelope, as PCM16 little endian.
Uint8List pcmTone(double freq, int ms, {double amp = 0.3, int sampleRate = 24000}) {
  final n = (sampleRate * ms / 1000).round();
  final bytes = Uint8List(n * 2);
  final data = ByteData.view(bytes.buffer);
  for (var i = 0; i < n; i++) {
    final t = i / sampleRate;
    // 4ms attack so the note does not click, then exponential decay.
    final attack = math.min(1.0, t / 0.004);
    final decay = math.exp(-t / (ms / 1000 / 3));
    final v = math.sin(2 * math.pi * freq * t) * amp * attack * decay;
    data.setInt16(i * 2, (v * 32767).round().clamp(-32768, 32767), Endian.little);
  }
  return bytes;
}

/// A run of notes, each [noteMs] long, back to back.
Uint8List pcmSequence(List<double> freqs,
    {int noteMs = 120, double amp = 0.3, int sampleRate = 24000}) {
  final parts = [for (final f in freqs) pcmTone(f, noteMs, amp: amp, sampleRate: sampleRate)];
  final out = Uint8List(parts.fold<int>(0, (a, p) => a + p.length));
  var at = 0;
  for (final p in parts) {
    out.setRange(at, at + p.length, p);
    at += p.length;
  }
  return out;
}

/// The buffer for each effect. Pure, so it is unit-tested directly.
Uint8List soundBuffer(SoundId id) => switch (id) {
      SoundId.tap => pcmTone(800, 45, amp: 0.18),
      // Rising major third: pleasant, unambiguous "that was right".
      SoundId.correct => pcmSequence([659, 988], noteMs: 110),
      // Low, short buzz.
      SoundId.wrong => pcmTone(196, 260, amp: 0.28),
      SoundId.tick => pcmTone(1200, 60, amp: 0.12),
      // Ascending triad for the end of a session.
      SoundId.complete => pcmSequence([523, 659, 784], noteMs: 150),
    };

/// Plays the effects through the same PCM channel the voice session uses.
/// Muted while the voice companion is talking so the two do not fight over
/// the output, and honouring the Sound effects toggle in Settings.
class SoundService {
  SoundService(this._isEnabled);
  final bool Function() _isEnabled;
  bool _ready = false;
  final Map<SoundId, Uint8List> _cache = {};
  bool muted = false;
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);
  SoundId? _lastId;

  /// The memory assessment's tile tone (the prototype's playTone(FREQS[i])).
  Future<void> playTile(int index) => _playRaw(tileTone(index));

  Future<void> play(SoundId id) =>
      _playRaw(_cache.putIfAbsent(id, () => soundBuffer(id)), id: id);

  Future<void> _playRaw(Uint8List buf, {SoundId? id}) async {
    if (muted || !_isEnabled()) return;
    // Throttle repeats so a fast game cannot queue a wall of buffers.
    final now = DateTime.now();
    if (id != null &&
        id == _lastId &&
        now.difference(_last).inMilliseconds < 60) {
      return;
    }
    _last = now;
    _lastId = id;
    try {
      if (!_ready) {
        await FlutterPcmSound.setup(sampleRate: 24000, channelCount: 1);
        FlutterPcmSound.start();
        _ready = true;
      }
      await FlutterPcmSound.feed(PcmArrayInt16(
          bytes: ByteData.view(buf.buffer, buf.offsetInBytes, buf.length)));
    } catch (_) {
      // No audio device (tests, headless desktop): stay silent.
    }
  }
}

final soundServiceProvider = Provider<SoundService>((ref) => SoundService(
    () => ref.read(appSettingsProvider).soundEnabled));

/// Fires one effect when the widget first appears (session complete, result
/// screens), without turning the whole screen into a stateful consumer.
class PlaySoundOnMount extends ConsumerStatefulWidget {
  const PlaySoundOnMount(this.id, {super.key});
  final SoundId id;

  @override
  ConsumerState<PlaySoundOnMount> createState() => _PlaySoundOnMountState();
}

class _PlaySoundOnMountState extends ConsumerState<PlaySoundOnMount> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(soundServiceProvider).play(widget.id));
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
