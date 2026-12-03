import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/audio/sound.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/prefs.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../ai_analysis/presentation/widgets/flow_bits.dart';
import '../../home/presentation/widgets/home_cards.dart';
import '../domain/exercise_models.dart';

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
    final prefs = ref.read(sharedPrefsProvider);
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          children: [
            FadeUp(
              child: Column(children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: t.brandGradient,
                  ),
                  child: const Icon(Icons.check_rounded,
                      color: Colors.white, size: 44),
                ),
                const SizedBox(height: 14),
                Text(l.scHeroTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(l.scHeroDesc,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: OmegaPalette.slate)),
              ]),
            ),
            const SizedBox(height: 20),
            FadeUp(
              delayMs: 150,
              child: Row(children: [
                _StatCard(
                    icon: Icons.star_rounded,
                    color: OmegaPalette.warning,
                    label: l.scStatScoreLabel,
                    value: totalScore),
                const SizedBox(width: 10),
                _StatCard(
                    icon: Icons.check_circle_outline_rounded,
                    color: OmegaPalette.success,
                    label: l.scStatExercisesLabel,
                    value: exercises.length),
              ]),
            ),
            const SizedBox(height: 10),
            FadeUp(
              delayMs: 220,
              child: Row(children: [
                _StatCard(
                    icon: Icons.track_changes_rounded,
                    color: OmegaPalette.blue,
                    label: l.scStatAccuracyLabel,
                    value: avgAccuracy,
                    suffix: '%'),
                const SizedBox(width: 10),
                _StatCard(
                    icon: Icons.schedule_rounded,
                    color: OmegaPalette.purple,
                    label: l.scStatTimeLabel,
                    value: totalMinutes,
                    suffix: ' ${l.scStatTimeUnit}'),
              ]),
            ),
            const SizedBox(height: 20),
            FadeUp(
              delayMs: 300,
              child: _CompareCard(
                title: l.scSessionCompareTitle,
                labelBefore: l.scSessBeforeLabel,
                labelAfter: l.scSessAfterLabel,
                comp: sessComp,
              ),
            ),
            const SizedBox(height: 10),
            FadeUp(
              delayMs: 340,
              child: _CompareCard(
                title: l.scWeeklyCompareTitle,
                labelBefore: l.scWeekLastLabel,
                labelAfter: l.scWeekThisLabel,
                comp: weekComp,
              ),
            ),
            const SizedBox(height: 10),
            FadeUp(
              delayMs: 380,
              child: _CompareCard(
                title: l.scOverallCompareTitle,
                labelBefore: l.scOverallStartLabel,
                labelAfter: l.scOverallNowLabel,
                comp: overallComp,
              ),
            ),
            const SizedBox(height: 20),
            FlowSectionHead(l.scExercisesSectionTitle, delayMs: 420),
            const SizedBox(height: 10),
            FadeUp(
              delayMs: 450,
              child: Container(
                decoration: BoxDecoration(
                  color: OmegaPalette.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: OmegaPalette.border),
                ),
                child: Column(children: [
                  for (var i = 0; i < exercises.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, color: OmegaPalette.border),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      child: Row(children: [
                        Icon(skillIcon(exercises[i].key),
                            size: 20, color: OmegaPalette.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(skillName(l, exercises[i].key),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                        ),
                        Text('${exercises[i].minutes} ${l.scMins}',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(color: OmegaPalette.slate)),
                        const SizedBox(width: 10),
                        Text('${exercises[i].accuracy}%',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: exercises[i].done
                                        ? OmegaPalette.success
                                        : OmegaPalette.slate)),
                      ]),
                    ),
                  ],
                ]),
              ),
            ),
            const SizedBox(height: 16),
            FadeUp(
              delayMs: 500,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: t.brandGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.auto_awesome_rounded,
                          color: Colors.white, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.scAiLabel,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800)),
                              const SizedBox(height: 4),
                              Text(insight,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: Colors.white
                                              .withValues(alpha: 0.92))),
                            ]),
                      ),
                    ]),
              ),
            ),
            const SizedBox(height: 20),
            FadeUp(
              delayMs: 560,
              child: GradientButton(
                  label: l.scHomeLabel,
                  onPressed: () => context.go(Routes.home)),
            ),
          ],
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

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.icon,
      required this.color,
      required this.label,
      required this.value,
      this.suffix = ''});
  final IconData icon;
  final Color color;
  final String label, suffix;
  final int value;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: OmegaPalette.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: OmegaPalette.border),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(label,
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(color: OmegaPalette.slate)),
              ),
            ]),
            const SizedBox(height: 8),
            CountUp(
              target: value,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall!
                  .copyWith(fontWeight: FontWeight.w900),
            ),
            if (suffix.isNotEmpty)
              Text(suffix,
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: OmegaPalette.slate)),
          ]),
        ),
      );
}

class _CompareCard extends StatelessWidget {
  const _CompareCard({
    required this.title,
    required this.labelBefore,
    required this.labelAfter,
    required this.comp,
  });
  final String title, labelBefore, labelAfter;
  final _Comparison comp;

  @override
  Widget build(BuildContext context) {
    final imp = comp.improvement;
    final color = imp > 2
        ? OmegaPalette.success
        : imp < -2
            ? OmegaPalette.error
            : OmegaPalette.slate;
    final icon = imp > 2
        ? Icons.trending_up_rounded
        : imp < -2
            ? Icons.trending_down_rounded
            : Icons.trending_flat_rounded;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: OmegaPalette.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: OmegaPalette.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 3),
              Text('${imp > 0 ? '+' : ''}$imp%',
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: color, fontWeight: FontWeight.w800)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        _bar(context, labelBefore, comp.before, OmegaPalette.slate),
        const SizedBox(height: 6),
        _bar(context, labelAfter, comp.after, OmegaPalette.primary),
      ]),
    );
  }

  Widget _bar(BuildContext context, String label, int value, Color color) {
    return Row(children: [
      SizedBox(
        width: 92,
        child: Text(label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: OmegaPalette.slate)),
      ),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: (value.clamp(0, 100)) / 100,
            minHeight: 8,
            color: color,
            backgroundColor: OmegaPalette.border,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text('$value%',
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(fontWeight: FontWeight.w800)),
    ]);
  }
}
