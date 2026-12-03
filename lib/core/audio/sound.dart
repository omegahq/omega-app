import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_pcm_sound/flutter_pcm_sound.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/device_files.dart';
import '../state/app_settings.dart';
import 'pulse_audio.dart';

/// Sound effects for assessments and games.
///
/// The prototype only ever made one sound: `playTone(freq)` in
/// assessment-memory.html, a 400ms sine with an exponential decay, played
/// when a tile lights up, using FREQS = [392, 494, 587, 659]. Everything here
/// is synthesized at runtime into PCM16, so there are no audio assets to
/// bundle and nothing to download.
///
/// Two playback backends, because no single plugin covers both targets:
/// flutter_pcm_sound on Android/iOS/macOS (the voice session already uses it
/// there) and libpulse on Linux, which flutter_pcm_sound does not support at
/// all. See pulse_audio.dart.
enum SoundId { tap, correct, wrong, tick, complete }

/// Tile frequencies of the memory assessment, in the prototype's order.
const tileFrequencies = [392.0, 494.0, 587.0, 659.0];

/// The rate the effects are synthesized at.
const soundSampleRate = 24000;

/// A 400ms sine with exponential decay, exactly the prototype's playTone.
Uint8List tileTone(int index) =>
    pcmTone(tileFrequencies[index % tileFrequencies.length], 400);

/// One sine note with an exponential decay envelope, as PCM16 little endian.
Uint8List pcmTone(double freq, int ms,
    {double amp = 0.3, int sampleRate = soundSampleRate}) {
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
    {int noteMs = 120, double amp = 0.3, int sampleRate = soundSampleRate}) {
  final parts = [
    for (final f in freqs) pcmTone(f, noteMs, amp: amp, sampleRate: sampleRate)
  ];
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

/// Whether effects go through libpulse rather than flutter_pcm_sound.
bool get usesPulseAudio => !kIsWeb && isLinuxHost;

/// Effects repeated within this window are dropped, so a fast game cannot
/// queue a wall of tones.
const soundThrottle = Duration(milliseconds: 60);

bool shouldThrottle(
        SoundId? lastId, DateTime last, SoundId id, DateTime now) =>
    id == lastId && now.difference(last) < soundThrottle;

/// Plays the effects, honouring the Sound effects toggle in Settings.
///
/// The audio device is opened on first use, not at launch, so an app that
/// never makes a sound never opens one. If the backend cannot start on this
/// machine the failure is logged once and playback becomes a no-op: a game tap
/// must never throw because audio is unavailable.
class SoundService {
  SoundService(this._isEnabled);
  final bool Function() _isEnabled;

  final PulsePlayer _pulse = PulsePlayer();
  bool _pcmReady = false;
  bool _broken = false;

  /// Set while the voice companion is talking, so effects do not talk over it.
  bool muted = false;

  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);
  SoundId? _lastId;

  /// Why nothing is audible, when nothing is.
  String? get lastError => _pulse.lastError;

  /// The memory assessment's tile tone (the prototype's playTone(FREQS[i])).
  Future<void> playTile(int index) => _play(tileTone(index));

  Future<void> play(SoundId id) async {
    if (muted || !_isEnabled() || _broken) return;
    // Throttle repeats so a fast game cannot queue a wall of tones.
    final now = DateTime.now();
    if (shouldThrottle(_lastId, _last, id, now)) return;
    _last = now;
    _lastId = id;
    await _play(soundBuffer(id));
  }

  Future<void> _play(Uint8List pcm16) async {
    if (muted || !_isEnabled() || _broken) return;
    if (usesPulseAudio) {
      if (!await _pulse.ensureStarted()) {
        _broken = true;
        return;
      }
      _pulse.play(pcm16, soundSampleRate);
      return;
    }
    try {
      if (!_pcmReady) {
        await FlutterPcmSound.setup(
            sampleRate: soundSampleRate, channelCount: 1);
        FlutterPcmSound.start();
        _pcmReady = true;
      }
      await FlutterPcmSound.feed(PcmArrayInt16(
          bytes: ByteData.view(pcm16.buffer, pcm16.offsetInBytes, pcm16.length)));
    } catch (e) {
      _broken = true;
      debugPrint('Omega sound effects disabled: $e');
    }
  }

  Future<void> dispose() async {
    await _pulse.dispose();
    if (!usesPulseAudio && _pcmReady) {
      try {
        await FlutterPcmSound.release();
      } catch (_) {
        // Nothing to release.
      }
      _pcmReady = false;
    }
  }
}

final soundServiceProvider = Provider<SoundService>((ref) {
  final service =
      SoundService(() => ref.read(appSettingsProvider).soundEnabled);
  ref.onDispose(service.dispose);
  return service;
});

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
