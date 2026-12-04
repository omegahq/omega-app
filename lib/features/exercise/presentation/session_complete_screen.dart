import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/audio/sound.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../ai_analysis/presentation/widgets/flow_bits.dart';
import '../../home/presentation/widgets/home_cards.dart';
import '../domain/exercise_models.dart';
import '../../demo/data/demo_mode.dart';

final _rng = Random();
int _rnd(int min, int max) => min + _rng.nextInt(max - min + 1);

class _Comparison {
  const _Comparison(this.before, this.after);
  final int before, after;
  int get improvement => after - before;
}

/// Port of session-complete.html: session stats, session/weekly/overall
/// comparisons (persisted like the prototype's localStorage keys), today's
/// exercise list, AI insight, and back-to-home.
class SessionCompleteScreen extends ConsumerWidget {
  const SessionCompleteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final prefs = ref.watch(dataPrefsProvider);
    final history = ref.read(exerciseHistoryStoreProvider);
    final queueStore = ref.read(workoutQueueStoreProvider);

    final queue = queueStore.getQueue(const []);
    final exercises = [
      for (final ex in queue)
        (
          key: ex.key,
          minutes: ex.minutes,
          accuracy: history.skillAccuracy(ex.key),
          done: ex.done,
        ),
    ];
    final totalScore =
        exercises.fold<int>(0, (sum, e) => sum + e.accuracy * 10);
    final totalMinutes =
        exercises.fold<int>(0, (sum, e) => sum + e.minutes);
    final avgAccuracy = exercises.isEmpty
        ? 0
        : (exercises.fold<int>(0, (sum, e) => sum + e.accuracy) /
                exercises.length)
            .round();

    final sessComp = _sessionComparison(prefs, avgAccuracy);
    final weekComp = _weeklyComparison(prefs, avgAccuracy);
    final overallComp = _overallComparison(prefs, avgAccuracy);

    final insight = _insight(l, exercises, avgAccuracy, sessComp);

    return Scaffold(
      backgroundColor: OmegaPalette.bg,
      // The sound lives outside the ListView: the list builds its children
      // lazily, so a child scrolled out of view is disposed and would play
      // the sound again when it scrolled back in.
      body: Stack(
        children: [
        const PlaySoundOnMount(SoundId.complete),
        SafeArea(
        // A plain scroll view, not a ListView: a lazy list disposes rows that
        // scroll out of view, so their FadeUp would replay on the way back.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(children: [
                const _HeroIcon(),
                const SizedBox(height: 12),
                FadeUp(
                  delayMs: 400,
                  child: Text(l.scHeroTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: ar ? 25 : 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: ar ? 0 : -0.5,
                          height: 1.2,
                          color: OmegaPalette.navy)),
                ),
                const SizedBox(height: 12),
                FadeUp(
                  delayMs: 550,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: Text(l.scHeroDesc,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: ar ? 14.5 : 13.5,
                            height: 1.6,
                            color: OmegaPalette.slate)),
                  ),
                ),
              ]),
            const SizedBox(height: 14),
            // .stats-grid: 2 columns, fades in at 0.7 s
            FadeUp(
              delayMs: 700,
              child: Column(children: [
                Row(children: [
                  _StatCard(
                      kind: 1,
                      icon: Icons.star_outline_rounded,
                      label: l.scStatScoreLabel,
                      value: totalScore),
                  const SizedBox(width: 10),
                  _StatCard(
                      kind: 2,
                      icon: Icons.check_circle_outline_rounded,
                      label: l.scStatExercisesLabel,
                      value: exercises.length),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  _StatCard(
                      kind: 3,
                      icon: Icons.track_changes_rounded,
                      label: l.scStatAccuracyLabel,
                      value: avgAccuracy,
                      suffix: '%'),
                  const SizedBox(width: 10),
                  _StatCard(
                      kind: 4,
                      icon: Icons.schedule_rounded,
                      label: l.scStatTimeLabel,
                      value: totalMinutes,
                      suffix: l.scStatTimeUnit),
                ]),
              ]),
            ),
            const SizedBox(height: 14),
            FlowSectionHead(l.scSessionCompareTitle, delayMs: 850),
            const SizedBox(height: 14),
            FadeUp(
              delayMs: 900,
              dy: 14,
              child: _CompareCard(
                kind: 0,
                labelBefore: l.scSessBeforeLabel,
                labelAfter: l.scSessAfterLabel,
                comp: sessComp,
              ),
            ),
            const SizedBox(height: 14),
            FlowSectionHead(l.scWeeklyCompareTitle, delayMs: 1000),
            const SizedBox(height: 14),
            FadeUp(
              delayMs: 1050,
              dy: 14,
              child: _CompareCard(
                kind: 1,
                labelBefore: l.scWeekLastLabel,
                labelAfter: l.scWeekThisLabel,
                comp: weekComp,
              ),
            ),
            const SizedBox(height: 14),
            FlowSectionHead(l.scOverallCompareTitle, delayMs: 1150),
            const SizedBox(height: 14),
            FadeUp(
              delayMs: 1200,
              dy: 14,
              child: _CompareCard(
                kind: 2,
                labelBefore: l.scOverallStartLabel,
                labelAfter: l.scOverallNowLabel,
                comp: overallComp,
              ),
            ),
            const SizedBox(height: 14),
            FlowSectionHead(l.scExercisesSectionTitle, delayMs: 1300),
            const SizedBox(height: 14),
            // .exercises-list: separate rows, 8px apart
            FadeUp(
              delayMs: 1350,
              child: Column(children: [
                for (var i = 0; i < exercises.length; i++)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                    child: _ExerciseRow(
                        skill: exercises[i].key,
                        name: skillName(l, exercises[i].key),
                        meta: '${exercises[i].minutes} ${l.scMins}',
                        accuracy: exercises[i].accuracy,
                        ar: ar),
                  ),
              ]),
            ),
            const SizedBox(height: 14),
            // .ai-insight
            FadeUp(
              delayMs: 1500,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [
                        OmegaPalette.purple.withValues(alpha: 0.10),
                        OmegaPalette.blue.withValues(alpha: 0.08),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                  borderRadius: t.rLg,
                  border: Border.all(
                      color: OmegaPalette.purple.withValues(alpha: 0.25),
                      width: 1.5),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: t.brandGradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                            color: OmegaPalette.purple.withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6)),
                      ],
                    ),
                    child: const Icon(Icons.auto_awesome_rounded,
                        color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ar ? l.scAiLabel : l.scAiLabel.toUpperCase(),
                              style: TextStyle(
                                  fontSize: ar ? 11.5 : 10.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: ar ? 0 : 0.5,
                                  color: OmegaPalette.purple)),
                          const SizedBox(height: 3),
                          Text(insight,
                              style: TextStyle(
                                  fontSize: ar ? 13.5 : 12.5,
                                  fontWeight: FontWeight.w500,
                                  height: 1.55,
                                  color: OmegaPalette.navy)),
                        ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 26),
            FadeUp(
              delayMs: 1650,
              durationMs: 700,
              dy: 20,
              child: GradientButton(
                  label: l.scHomeLabel,
                  onPressed: () => context.go(Routes.home)),
            ),
          ],
          ),
        ),
        ),
        ],
      ),
    );
  }

  _Comparison _sessionComparison(SharedPreferences prefs, int current) {
    var before = prefs.getInt('omega_last_session_accuracy') ?? 0;
    if (before == 0) before = max(40, current - _rnd(8, 15));
    prefs.setInt('omega_last_session_accuracy', current);
    return _Comparison(before, current);
  }

  _Comparison _weeklyComparison(SharedPreferences prefs, int current) {
    var last = prefs.getInt('omega_last_week_accuracy') ?? 0;
    if (last == 0) last = max(40, current - _rnd(5, 12));
    prefs.setInt('omega_last_week_accuracy', current);
    return _Comparison(last, current);
  }

  _Comparison _overallComparison(SharedPreferences prefs, int current) {
    var start = prefs.getInt('omega_starting_accuracy') ?? 0;
    if (start == 0) {
      start = max(35, current - _rnd(15, 30));
      prefs.setInt('omega_starting_accuracy', start);
    }
    return _Comparison(start, current);
  }

  String _insight(AppLocalizations l,
      List<({String key, int minutes, int accuracy, bool done})> exercises,
      int avg,
      _Comparison sessComp) {
    var base = l.scInsightGood;
    if (avg >= 75) {
      base = l.scInsightGreat;
    } else if (avg < 50) {
      base = l.scInsightLow;
    }
    if (sessComp.improvement >= 5) {
      base = '$base ${l.scInsightImproved}';
    } else if (sessComp.improvement.abs() < 3 && avg > 60) {
      base = '$base ${l.scInsightSame}';
    }
    if (exercises.length >= 2) {
      final sorted = [...exercises]
        ..sort((a, b) => a.accuracy.compareTo(b.accuracy));
      final weakest = sorted.first;
      if (weakest.accuracy < 55) {
        base =
            '$base ${l.scInsightNeedFocus(skillName(l, weakest.key))}';
      }
    }
    return base;
  }
}

/// .hero-icon: 100px, pops in (scale 0.4 to 1.15 to 1, turning from -20 to 0
/// degrees) with a soft glow; the 84px gradient disc holds a white check.
class _HeroIcon extends StatelessWidget {
  const _HeroIcon();
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return FadeUp(
      delayMs: 100,
      durationMs: 900,
      dy: 0,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1000),
        curve: const Cubic(0.34, 1.56, 0.64, 1),
        builder: (_, v, c) => Transform.rotate(
            angle: -0.35 * (1 - v.clamp(0.0, 1.2)),
            child: Transform.scale(scale: 0.4 + 0.6 * v, child: c)),
        child: SizedBox(
          width: 100,
          height: 100,
          child: Center(
            child: Container(
              key: const Key('scHeroIcon'),
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: t.brandGradient,
                boxShadow: [
                  BoxShadow(
                      color: OmegaPalette.primary.withValues(alpha: 0.35),
                      blurRadius: 32,
                      offset: const Offset(0, 12)),
                ],
              ),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 42),
            ),
          ),
        ),
      ),
    );
  }
}

/// .stat-card: white, 3px coloured left edge, 26px icon tile, label, value.
class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.kind,
      required this.icon,
      required this.label,
      required this.value,
      this.suffix = ''});
  final int kind; // 1..4 picks the gradient
  final IconData icon;
  final String label, suffix;
  final int value;

  static const _grads = {
    1: [Color(0xFF0E9487), Color(0xFF2EC4B6)],
    2: [Color(0xFF22C55E), Color(0xFF4ADE80)],
    3: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
    4: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
  };

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final g = _grads[kind]!;
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: OmegaPalette.card,
          borderRadius: context.tokens.rLg,
          border: Border.all(color: OmegaPalette.border, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: 3,
            child: DecoratedBox(
                decoration: BoxDecoration(
                    gradient: LinearGradient(
                        colors: g,
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter))),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                            colors: g,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, size: 13, color: Colors.white),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(ar ? label : label.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: ar ? 11.5 : 10.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: ar ? 0 : 0.3,
                              color: OmegaPalette.slate)),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        CountUp(
                          target: value,
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                              height: 1,
                              color: OmegaPalette.navy,
                              fontFeatures: [const FontFeature.tabularFigures()]),
                        ),
                        if (suffix.isNotEmpty) ...[
                          const SizedBox(width: 3),
                          Text(suffix,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: OmegaPalette.slate)),
                        ],
                      ]),
                ]),
          ),
        ]),
      ),
    );
  }
}

/// .compare-card: xl card with a 4px top bar, before and after bars that
/// fill after a 1 s delay, and an improvement badge.
class _CompareCard extends StatelessWidget {
  const _CompareCard({
    required this.kind,
    required this.labelBefore,
    required this.labelAfter,
    required this.comp,
  });
  final int kind; // 0 session, 1 weekly, 2 overall
  final String labelBefore, labelAfter;
  final _Comparison comp;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final imp = comp.improvement;
    final color = imp > 2
        ? OmegaPalette.success
        : imp < -2
            ? OmegaPalette.error
            : OmegaPalette.slate;
    final icon = imp > 2
        ? Icons.keyboard_arrow_up_rounded
        : imp < -2
            ? Icons.keyboard_arrow_down_rounded
            : Icons.remove_rounded;
    final top = switch (kind) {
      0 => t.brandGradient,
      1 => const LinearGradient(
          colors: [Color(0xFF22C55E), Color(0xFF4ADE80)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight),
      _ => const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)]),
    };
    return Container(
      decoration: BoxDecoration(
        color: OmegaPalette.card,
        borderRadius: t.rXl,
        border: Border.all(color: OmegaPalette.border, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 4,
            child: DecoratedBox(decoration: BoxDecoration(gradient: top))),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bar(labelBefore, comp.before, false, ar),
                const SizedBox(height: 12),
                _bar(labelAfter, comp.after, true, ar),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(icon, size: 14, color: color),
                    const SizedBox(width: 5),
                    Text('${imp > 2 ? '+' : ''}$imp%',
                        style: TextStyle(
                            fontSize: ar ? 13 : 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: ar ? 0 : 0.2,
                            color: color,
                            fontFeatures: const [
                              FontFeature.tabularFigures()
                            ])),
                  ]),
                ),
              ]),
        ),
      ]),
    );
  }

  Widget _bar(String label, int value, bool after, bool ar) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Flexible(
          child: Text(label,
              style: TextStyle(
                  fontSize: ar ? 12.5 : 11.5,
                  fontWeight: FontWeight.w700,
                  color: OmegaPalette.navy)),
        ),
        Text('$value%',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
                color: after ? OmegaPalette.primary : OmegaPalette.slate)),
      ]),
      const SizedBox(height: 5),
      _FillBar(value: value, after: after),
    ]);
  }
}

/// .compare-track and .compare-fill: an 8px track whose fill grows over
/// 1.2 s after a 1.2 s delay.
class _FillBar extends StatefulWidget {
  const _FillBar({required this.value, required this.after});
  final int value;
  final bool after;
  @override
  State<_FillBar> createState() => _FillBarState();
}

class _FillBarState extends State<_FillBar> {
  bool _go = false;
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _go = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.value.clamp(0, 100) / 100;
    return Container(
      key: Key(widget.after ? 'fillAfter' : 'fillBefore'),
      height: 8,
      decoration: BoxDecoration(
        color: OmegaPalette.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      clipBehavior: Clip.antiAlias,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: AnimatedFractionallySizedBox(
          duration: const Duration(milliseconds: 1200),
          curve: const Cubic(0.65, 0, 0.35, 1),
          widthFactor: _go ? v : 0,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: widget.after
                  ? context.tokens.brandGradient
                  : LinearGradient(colors: [
                      OmegaPalette.slate.withValues(alpha: 0.5),
                      OmegaPalette.slate.withValues(alpha: 0.7),
                    ]),
              boxShadow: widget.after
                  ? [
                      BoxShadow(
                          color: OmegaPalette.primary.withValues(alpha: 0.4),
                          blurRadius: 8)
                    ]
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// .exercise-row: 36px gradient icon tile, name and minutes, accuracy chip
/// (green at 70+, amber at 40+, red below).
class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow(
      {required this.skill,
      required this.name,
      required this.meta,
      required this.accuracy,
      required this.ar});
  final String skill, name, meta;
  final int accuracy;
  final bool ar;

  @override
  Widget build(BuildContext context) {
    final c = accuracy >= 70
        ? OmegaPalette.success
        : accuracy >= 40
            ? OmegaPalette.warning
            : OmegaPalette.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: OmegaPalette.card,
        borderRadius: context.tokens.rLg,
        border: Border.all(color: OmegaPalette.border, width: 1.5),
      ),
      child: Row(children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: skillGradient(skill),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(skillIcon(skill), size: 18, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: ar ? 14 : 13,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: OmegaPalette.navy)),
                const SizedBox(height: 2),
                Text(meta,
                    style: TextStyle(
                        fontSize: ar ? 11.5 : 10.5,
                        fontWeight: FontWeight.w500,
                        color: OmegaPalette.slate)),
              ]),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text('$accuracy%',
              style: TextStyle(
                  fontSize: ar ? 11.5 : 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: ar ? 0 : 0.3,
                  color: c)),
        ),
      ]),
    );
  }
}
