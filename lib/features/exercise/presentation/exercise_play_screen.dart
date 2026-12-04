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

  /// The status line: whatever the game set, or "Question N" for the
  /// question games (reasoning, problem, visual) between answers.
  String _statusLine(AppLocalizations l) {
    if (s.statusMain.isNotEmpty) return s.statusMain;
    if (counting || gameOver != null) return '';
    if (exerciseKey == 'reasoning' ||
        exerciseKey == 'problem' ||
        exerciseKey == 'visual') {
      return '${l.plQNumber} ${(s.currentIdx + 1).clamp(1, s.totalRounds)}';
    }
    return '';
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
                // Top bar: exit + HUD (exercise-play.html .topbar / .hud)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(22, 12, 22, 0),
                  child: Row(
                    children: [
                      _ExitButton(onTap: _confirmExit),
                      const Spacer(),
                      _HudBox(
                        key: const Key('hudRound'),
                        color: OmegaPalette.primary,
                        icon: Icons.schedule,
                        text: '${(s.currentIdx + 1).clamp(1, s.totalRounds)}/${s.totalRounds}',
                      ),
                      const SizedBox(width: 6),
                      _HudBox(
                        key: const Key('hudScore'),
                        color: OmegaPalette.success,
                        icon: Icons.star_border_rounded,
                        text: '${s.score}',
                      ),
                      const SizedBox(width: 6),
                      _HudBox(
                        key: const Key('hudLives'),
                        color: OmegaPalette.navy,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        hearts: s.lives,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Status line with the pulsing dot, then the progress pips.
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 46),
                  child: Center(
                    child: _statusLine(l).isEmpty
                        ? const SizedBox.shrink()
                        : _StatusText(_statusLine(l)),
                  ),
                ),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < s.totalRounds && i < 12; i++)
                        _Pip(
                          key: Key('pip$i'),
                          state: i < s.pips.length ? s.pips[i] : null,
                          current: i == s.currentIdx && !counting,
                        ),
                    ],
                  ),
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
                  // memory and attention open with "Watch carefully...";
                  // the question games show "Question N" instead.
                  s.statusMain = exerciseKey == 'memory' ||
                          exerciseKey == 'attention'
                      ? l.plWatch
                      : '';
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
}

class _ExitButton extends StatelessWidget {
  const _ExitButton({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
        key: const Key('exitBtn'),
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: OmegaPalette.glass.withValues(alpha: 0.7),
            border: Border.all(
                color: OmegaPalette.primary.withValues(alpha: 0.15)),
            boxShadow: [
              BoxShadow(
                  color: OmegaPalette.navy.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Icon(Icons.close_rounded,
              size: 15, color: OmegaPalette.slate),
        ),
      );
}

/// One pill of the HUD: an icon and a value, or the row of lives.
class _HudBox extends StatelessWidget {
  const _HudBox({
    super.key,
    required this.color,
    this.icon,
    this.text,
    this.hearts,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });
  final Color color;
  final IconData? icon;
  final String? text;
  final int? hearts;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: OmegaPalette.glass.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: OmegaPalette.primary.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
              color: OmegaPalette.navy.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 4)),
        ],
      ),
      child: hearts != null
          ? Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: i == 0 ? 0 : 3),
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 400),
                    scale: i < hearts! ? 1 : 0.85,
                    child: Icon(Icons.favorite_rounded,
                        size: 12,
                        color: i < hearts!
                            ? OmegaPalette.error
                            : OmegaPalette.error.withValues(alpha: 0.2)),
                  ),
                ),
            ])
          : Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Text(text!,
                  style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: color,
                      fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
    );
  }
}

/// .status-text: a pulsing teal dot and the status line.
class _StatusText extends StatefulWidget {
  const _StatusText(this.text);
  final String text;
  @override
  State<_StatusText> createState() => _StatusTextState();
}

class _StatusTextState extends State<_StatusText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(seconds: 1))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _c,
          builder: (_, __) => Opacity(
            opacity: 1 - 0.5 * _c.value,
            child: Transform.scale(
              scale: 1 + 0.4 * _c.value,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                    shape: BoxShape.circle, color: OmegaPalette.primary),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(widget.text,
              key: const Key('statusText'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: ar ? 15.5 : 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: ar ? 0 : -0.2,
                  color: OmegaPalette.navy)),
        ),
      ],
    );
  }
}

/// .pip: faint teal; correct is green and wrong is red, both with a glow.
/// The current round gets the brand gradient, slightly larger.
class _Pip extends StatelessWidget {
  const _Pip({super.key, required this.state, required this.current});
  final String? state;
  final bool current;
  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      'correct' => OmegaPalette.success,
      'wrong' => OmegaPalette.error,
      _ => null,
    };
    final gradient = color == null && current ? context.tokens.brandGradient : null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 8,
      height: 8,
      margin: const EdgeInsets.symmetric(horizontal: 2.5),
      transform: Matrix4.diagonal3Values(
          current && color == null ? 1.1 : 1.0,
          current && color == null ? 1.1 : 1.0,
          1),
      transformAlignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: gradient != null
            ? null
            : color ?? OmegaPalette.primary.withValues(alpha: 0.12),
        gradient: gradient,
        boxShadow: color != null
            ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6)]
            : gradient != null
                ? [
                    BoxShadow(
                        color: OmegaPalette.primary.withValues(alpha: 0.4),
                        blurRadius: 6)
                  ]
                : null,
      ),
    );
  }
}

/// Full-screen overlay base: .overlay (light, 94% opaque, fades in).
class _Overlay extends StatelessWidget {
  const _Overlay({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 350),
        builder: (_, v, c) => Opacity(opacity: v, child: c),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: OmegaPalette.bg.withValues(alpha: 0.94),
          padding: const EdgeInsets.all(30),
          child: Center(child: child),
        ),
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
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return _Overlay(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // countIn: pops from 0.5 to 1.15 to 1 over 0.9 s
          TweenAnimationBuilder<double>(
            key: ValueKey(i),
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            builder: (_, v, child) {
              final scale = v < 0.6 ? 0.5 + (v / 0.6) * 0.65 : 1.15 - ((v - 0.6) / 0.4) * 0.15;
              return Opacity(
                opacity: (v / 0.6).clamp(0.0, 1.0),
                child: Transform.scale(scale: scale, child: child),
              );
            },
            child: ShaderMask(
              shaderCallback: (r) => context.tokens.textGradient.createShader(r),
              blendMode: BlendMode.srcIn,
              child: Text(_seq[i],
                  key: const Key('countdownNum'),
                  style: const TextStyle(
                      fontSize: 110,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -4,
                      height: 1,
                      color: Colors.white)),
            ),
          ),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(widget.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: ar ? 15 : 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    height: 1.5,
                    color: OmegaPalette.slate)),
          ),
        ],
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
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final diff = lastAccuracy == null ? null : accuracy - lastAccuracy!;
    final good = isWin ? OmegaPalette.success : OmegaPalette.error;
    final cmpColor = diff == null || diff == 0
        ? OmegaPalette.slate
        : diff > 0
            ? OmegaPalette.success
            : OmegaPalette.error;
    return _Overlay(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // gameOverPop: scale 0.3 -> 1.1 -> 1
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              builder: (_, v, c) {
                final scale =
                    v < 0.6 ? 0.3 + (v / 0.6) * 0.8 : 1.1 - ((v - 0.6) / 0.4) * 0.1;
                return Transform.scale(scale: scale, child: c);
              },
              child: Container(
                key: Key(isWin ? 'gameOverWin' : 'gameOverLose'),
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isWin
                        ? const [Color(0xFF22C55E), Color(0xFF4ADE80)]
                        : const [Color(0xFFEF4444), Color(0xFFF87171)],
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: good.withValues(alpha: 0.4),
                        blurRadius: 40,
                        offset: const Offset(0, 20)),
                  ],
                ),
                child: const Icon(Icons.check_rounded,
                    size: 50, color: Colors.white),
              ),
            ),
            const SizedBox(height: 18),
            Text(isWin ? '🏆 ${l.plCorrect}' : l.plGameOverTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: ar ? 25 : 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: ar ? 0 : -0.5,
                    color: OmegaPalette.navy)),
            const SizedBox(height: 18),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Text(l.plGameOverSub,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: ar ? 14.5 : 13.5,
                      fontWeight: FontWeight.w500,
                      height: 1.55,
                      color: OmegaPalette.slate)),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Stat(
                    label: l.plScore,
                    value: '$score',
                    color: OmegaPalette.success),
                const SizedBox(width: 10),
                _Stat(
                    label: l.plCorrectCount,
                    value: '$correct',
                    color: OmegaPalette.primary),
              ],
            ),
            const SizedBox(height: 22),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: CustomPaint(
                painter: _DashedBox(
                    OmegaPalette.primary.withValues(alpha: 0.25),
                    context.tokens.radiusMd),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: OmegaPalette.primary.withValues(alpha: 0.06),
                    borderRadius: context.tokens.rMd,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: Text(l.plVsLastTime,
                          style: TextStyle(
                              fontSize: ar ? 13 : 12,
                              fontWeight: FontWeight.w600,
                              color: OmegaPalette.slate))),
                      const SizedBox(width: 8),
                      Flexible(
                          child: Text(
                        diff == null
                            ? l.plNoRecord
                            : diff > 0
                                ? '+$diff%'
                                : '$diff%',
                        key: const Key('compareValue'),
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: cmpColor,
                            fontFeatures: const [FontFeature.tabularFigures()]),
                      )),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 26),
            GradientButton(label: l.plFinishExercise, onPressed: onFinish),
          ],
        ),
      ),
    );
  }
}

/// .gameover-stat: white card, 1.5px border, value over an uppercase label.
class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});
  final String label, value;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      constraints: const BoxConstraints(minWidth: 80),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: OmegaPalette.card,
        borderRadius: context.tokens.rMd,
        border: Border.all(color: OmegaPalette.border, width: 1.5),
      ),
      child: Column(children: [
        Text(value,
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                height: 1,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()])),
        const SizedBox(height: 3),
        Text(ar ? label : label.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: ar ? 11 : 10,
                fontWeight: FontWeight.w600,
                letterSpacing: ar ? 0 : 0.3,
                color: OmegaPalette.slate)),
      ]),
    );
  }
}

class _DashedBox extends CustomPainter {
  _DashedBox(this.color, this.radius);
  final Color color;
  final double radius;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 4), paint);
        d += 7;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBox old) => old.color != color || old.radius != radius;
}
