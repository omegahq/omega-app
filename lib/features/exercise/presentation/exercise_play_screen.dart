import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../profile/data/profile_controller.dart';
import '../data/exercise_sessions_repository.dart';
import '../domain/exercise_models.dart';
import 'games/attention_game.dart';
import 'games/memory_game.dart';
import 'games/problem_game.dart';
import 'games/reasoning_game.dart';
import 'games/visual_game.dart';

/// Shared mutable play state, mirroring the prototype's `state` object.
class PlayState {
  int currentIdx = 0;
  int totalRounds = 8;
  int score = 0;
  int correctCount = 0;
  int wrongCount = 0;
  int lives = 3;
  bool locked = false;
  String statusMain = '';
  final List<String?> pips = List.filled(8, null);

  /// Per-round outcomes for the session row synced to Supabase.
  final List<Map<String, dynamic>> rounds = [];
}

/// Port of exercise-play.html: HUD (round counter, score, lives), status
/// line, pips, countdown overlay, the five game areas, and the game-over
/// overlay. Results persist via ExerciseHistoryStore exactly like the
/// prototype's localStorage keys.
class ExercisePlayScreen extends ConsumerStatefulWidget {
  const ExercisePlayScreen({super.key});

  @override
  ConsumerState<ExercisePlayScreen> createState() => _ExercisePlayScreenState();
}

class _ExercisePlayScreenState extends ConsumerState<ExercisePlayScreen> {
  final s = PlayState();
  String exerciseKey = 'memory';
  int exerciseMinutes = 10;
  bool counting = true;
  bool? gameOver; // null = playing, true = win, false = lost
  int finalAccuracy = 0;

  @override
  void initState() {
    super.initState();
    final queueStore = ref.read(workoutQueueStoreProvider);
    // Queue was already built and saved by the instructions screen; the
    // stored queue for today is returned as-is (plan is only a fallback).
    final queue = queueStore.getQueue(const []);
    final idx = queueStore.currentIndex;
    if (idx >= 0 && idx < queue.length) {
      exerciseKey = queue[idx].key;
      exerciseMinutes = queue[idx].minutes;
    }
  }

  /// Shared per-round bookkeeping for the turn-based games (memory,
  /// reasoning, problem, visual): score, pip, lives, advance.
  void roundDone(bool success) {
    if (gameOver != null) return;
    s.rounds.add({'round': s.currentIdx + 1, 'success': success});
    // The prototype's saveRoundResult (omega_history_<skill>) runs per round
    // in the memory game only; it feeds the "vs last time" comparison.
    if (exerciseKey == 'memory') {
      ref.read(exerciseHistoryStoreProvider).saveRoundResult(
          exerciseKey,
          RoundResult(
              round: s.currentIdx + 1,
              targets: 1,
              correct: success ? 1 : 0,
              wrong: success ? 0 : 1,
              success: success));
    }
    setState(() {
      if (success) {
        s.correctCount++;
        s.score += 10;
        s.pips[s.currentIdx] = 'correct';
      } else {
        s.wrongCount++;
        s.lives--;
        s.pips[s.currentIdx] = 'wrong';
      }
    });
    Future.delayed(Duration(milliseconds: success ? 700 : 1000), () {
      if (!mounted || gameOver != null) return;
      if (s.lives <= 0) {
        _showGameOver(false);
        return;
      }
      setState(() {
        s.currentIdx++;
        s.locked = false;
        s.statusMain = '';
      });
      if (s.currentIdx >= s.totalRounds) _showGameOver(true);
    });
  }

  /// Attention ends by time with its own accuracy (port of endAttnGame).
  void finishAttention(int hits, int missed, int wrongTaps) {
    final total = hits + missed;
    final accuracy = total > 0 ? (hits / total * 100).round() : 0;
    setState(() {
      s.correctCount = hits;
      s.wrongCount = wrongTaps;
      s.totalRounds = total > 0 ? total : 1;
    });
    _showGameOver(accuracy >= 50, accuracyOverride: accuracy);
  }

  void _showGameOver(bool isWin, {int? accuracyOverride}) {
    final accuracy = accuracyOverride ??
        (s.totalRounds > 0 ? (s.correctCount / s.totalRounds * 100).round() : 0);
    final history = ref.read(exerciseHistoryStoreProvider);
    history.saveExerciseResult(exerciseKey, accuracy, s.score);
    history.saveSessionLog(
        skill: exerciseKey,
        score: s.score,
        accuracy: accuracy,
        minutes: exerciseMinutes,
        personId: ref.read(profileProvider).currentPerson?.id);
    // Cross-device history for progress / parent dashboard. Fire-and-forget:
    // the local prefs copy above is the cache, sync failures are dropped.
    ref
        .read(exerciseSessionsRepositoryProvider)
        .saveSession(
          skill: exerciseKey,
          score: s.score,
          accuracy: accuracy,
          minutes: exerciseMinutes,
          personId: ref.read(profileProvider).currentPerson?.id,
          rounds: s.rounds,
        )
        .catchError((_) {});
    // Mark the current queue item done, like the prototype.
    final queueStore = ref.read(workoutQueueStoreProvider);
    final queue = queueStore.getQueue(const []);
    final idx = queueStore.currentIndex;
    if (idx >= 0 && idx < queue.length) {
      queue[idx] = queue[idx].copy(done: true);
      queueStore.saveQueue(queue);
    }
    setState(() {
      gameOver = isWin;
      finalAccuracy = accuracy;
    });
  }

  Future<void> _confirmExit() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l.plExitConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(MaterialLocalizations.of(ctx).okButtonLabel)),
        ],
      ),
    );
    if (ok == true && mounted) context.go(Routes.exerciseInstructions);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    final game = switch (exerciseKey) {
      'attention' => AttentionGame(state: s, onFinish: finishAttention),
      'reasoning' => ReasoningGame(
          key: ValueKey(s.currentIdx), state: s, onRound: roundDone),
      'problem' => ProblemGame(
          key: ValueKey(s.currentIdx), state: s, onRound: roundDone),
      'visual' => VisualGame(
          key: ValueKey(s.currentIdx), state: s, onRound: roundDone),
      _ => MemoryGame(
          key: ValueKey(s.currentIdx), state: s, onRound: roundDone),
    };

    return Scaffold(
      backgroundColor: OmegaPalette.bg,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Top bar: exit + HUD
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _confirmExit,
                        icon: const Icon(Icons.close_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: OmegaPalette.card,
                          side: const BorderSide(color: OmegaPalette.border),
                        ),
                      ),
                      const Spacer(),
                      _HudBox(
                          child: Text('${s.currentIdx + 1}/${s.totalRounds}',
                              style: _hudStyle(context))),
                      const SizedBox(width: 8),
                      _HudBox(
                        child: Row(children: [
                          const Icon(Icons.star_rounded,
                              size: 15, color: OmegaPalette.warning),
                          const SizedBox(width: 3),
                          Text('${s.score}', style: _hudStyle(context)),
                        ]),
                      ),
                      const SizedBox(width: 8),
                      _HudBox(
                        child: Row(children: [
                          for (var i = 0; i < 3; i++)
                            Icon(Icons.favorite_rounded,
                                size: 15,
                                color: i < s.lives
                                    ? OmegaPalette.error
                                    : OmegaPalette.border),
                        ]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Status + pips
                Text(s.statusMain,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < s.totalRounds && i < 12; i++)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: switch (i < s.pips.length ? s.pips[i] : null) {
                            'correct' => OmegaPalette.success,
                            'wrong' => OmegaPalette.error,
                            _ => i == s.currentIdx
                                ? OmegaPalette.primary
                                : OmegaPalette.border,
                          },
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Expanded(child: counting ? const SizedBox() : game),
              ],
            ),
            if (counting)
              _CountdownOverlay(
                label: l.plCountdownLabel,
                onDone: () => setState(() {
                  counting = false;
                  s.statusMain = l.plWatch;
                }),
              ),
            if (gameOver != null)
              _GameOverOverlay(
                isWin: gameOver!,
                score: s.score,
                correct: s.correctCount,
                accuracy: finalAccuracy,
                lastAccuracy: ref
                    .read(exerciseHistoryStoreProvider)
                    .lastSessionScore(exerciseKey),
                onFinish: () => context.go(Routes.exerciseInstructions),
              ),
          ],
        ),
      ),
    );
  }

  TextStyle _hudStyle(BuildContext context) => Theme.of(context)
      .textTheme
      .labelLarge!
      .copyWith(fontWeight: FontWeight.w800);
}

class _HudBox extends StatelessWidget {
  const _HudBox({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: OmegaPalette.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: OmegaPalette.border),
        ),
        child: child,
      );
}

class _CountdownOverlay extends StatefulWidget {
  const _CountdownOverlay({required this.label, required this.onDone});
  final String label;
  final VoidCallback onDone;
  @override
  State<_CountdownOverlay> createState() => _CountdownOverlayState();
}

class _CountdownOverlayState extends State<_CountdownOverlay> {
  static const _seq = ['3', '2', '1', 'GO!'];
  int i = 0;

  @override
  void initState() {
    super.initState();
    _tick();
  }

  Future<void> _tick() async {
    while (mounted && i < _seq.length - 1) {
      await Future.delayed(const Duration(milliseconds: 850));
      if (!mounted) return;
      setState(() => i++);
    }
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: OmegaPalette.navy.withValues(alpha: 0.75),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.label,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: Colors.white70)),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(_seq[i],
                  key: ValueKey(i),
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({
    required this.isWin,
    required this.score,
    required this.correct,
    required this.accuracy,
    required this.lastAccuracy,
    required this.onFinish,
  });
  final bool isWin;
  final int score, correct, accuracy;
  final int? lastAccuracy;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final diff = lastAccuracy == null ? null : accuracy - lastAccuracy!;
    return Container(
      color: OmegaPalette.navy.withValues(alpha: 0.75),
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.all(28),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: OmegaPalette.card,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isWin ? Icons.emoji_events_rounded : Icons.refresh_rounded,
              size: 56,
              color: isWin ? OmegaPalette.warning : OmegaPalette.slate,
            ),
            const SizedBox(height: 12),
            Text(isWin ? '🏆 ${l.plCorrect}' : l.plGameOverTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(l.plGameOverSub,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: OmegaPalette.slate)),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _Stat(
                      label: l.plScore,
                      value: '$score',
                      color: OmegaPalette.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Stat(
                      label: l.plCorrectCount,
                      value: '$correct',
                      color: OmegaPalette.success),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: OmegaPalette.bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l.plVsLastTime,
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(color: OmegaPalette.slate)),
                  Text(
                    diff == null
                        ? l.plNoRecord
                        : diff > 0
                            ? '+$diff%'
                            : '$diff%',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: diff == null || diff == 0
                              ? OmegaPalette.slate
                              : diff > 0
                                  ? OmegaPalette.success
                                  : OmegaPalette.error,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            GradientButton(label: l.plFinishExercise, onPressed: onFinish),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});
  final String label, value;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: [
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w900, color: color)),
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: OmegaPalette.slate)),
        ]),
      );
}
