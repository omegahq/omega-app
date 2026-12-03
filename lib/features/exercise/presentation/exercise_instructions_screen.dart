import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/top_bar.dart';
import '../../ai_analysis/domain/analysis.dart';
import '../../ai_analysis/presentation/widgets/flow_bits.dart';
import '../../profile/data/profile_controller.dart';
import '../domain/exercise_models.dart';
import 'widgets/exercise_illustration.dart';

class _SkillContent {
  const _SkillContent({
    required this.badge,
    required this.title,
    required this.sub,
    required this.rounds,
    required this.steps,
    required this.tip,
  });
  final String badge, title, sub, rounds, tip;
  final List<({String title, String hint})> steps;
}

_SkillContent _content(AppLocalizations l, String key) => switch (key) {
      'attention' => _SkillContent(
          badge: l.ixAttentionBadge,
          title: l.ixAttentionTitle,
          sub: l.ixAttentionSub,
          rounds: l.ixAttentionRounds,
          tip: l.ixAttentionTip,
          steps: [
            (title: l.ixAttentionStep1Title, hint: l.ixAttentionStep1Hint),
            (title: l.ixAttentionStep2Title, hint: l.ixAttentionStep2Hint),
            (title: l.ixAttentionStep3Title, hint: l.ixAttentionStep3Hint),
          ],
        ),
      'problem' => _SkillContent(
          badge: l.ixProblemBadge,
          title: l.ixProblemTitle,
          sub: l.ixProblemSub,
          rounds: l.ixProblemRounds,
          tip: l.ixProblemTip,
          steps: [
            (title: l.ixProblemStep1Title, hint: l.ixProblemStep1Hint),
            (title: l.ixProblemStep2Title, hint: l.ixProblemStep2Hint),
            (title: l.ixProblemStep3Title, hint: l.ixProblemStep3Hint),
          ],
        ),
      'visual' => _SkillContent(
          badge: l.ixVisualBadge,
          title: l.ixVisualTitle,
          sub: l.ixVisualSub,
          rounds: l.ixVisualRounds,
          tip: l.ixVisualTip,
          steps: [
            (title: l.ixVisualStep1Title, hint: l.ixVisualStep1Hint),
            (title: l.ixVisualStep2Title, hint: l.ixVisualStep2Hint),
            (title: l.ixVisualStep3Title, hint: l.ixVisualStep3Hint),
          ],
        ),
      'reasoning' => _SkillContent(
          badge: l.ixReasoningBadge,
          title: l.ixReasoningTitle,
          sub: l.ixReasoningSub,
          rounds: l.ixReasoningRounds,
          tip: l.ixReasoningTip,
          steps: [
            (title: l.ixReasoningStep1Title, hint: l.ixReasoningStep1Hint),
            (title: l.ixReasoningStep2Title, hint: l.ixReasoningStep2Hint),
            (title: l.ixReasoningStep3Title, hint: l.ixReasoningStep3Hint),
          ],
        ),
      _ => _SkillContent(
          badge: l.ixMemoryBadge,
          title: l.ixMemoryTitle,
          sub: l.ixMemorySub,
          rounds: l.ixMemoryRounds,
          tip: l.ixMemoryTip,
          steps: [
            (title: l.ixMemoryStep1Title, hint: l.ixMemoryStep1Hint),
            (title: l.ixMemoryStep2Title, hint: l.ixMemoryStep2Hint),
            (title: l.ixMemoryStep3Title, hint: l.ixMemoryStep3Hint),
          ],
        ),
    };

/// Port of exercise-instructions.html: shows the next undone item in today's
/// workout queue (badge, illustration circle, meta row, difficulty, steps,
/// tip) and starts exercise-play. When the whole queue is done it redirects
/// to session-complete, like the prototype.
class ExerciseInstructionsScreen extends ConsumerWidget {
  const ExerciseInstructionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final queueStore = ref.read(workoutQueueStoreProvider);
    final profile = ref.read(profileProvider);

    final plan = [
      for (final p in buildPriorities(profile.skillScores))
        (key: p.skill, rank: p.rank, minutes: p.minutes),
    ];
    final queue = queueStore.getQueue(plan);

    var idx = -1;
    for (var i = 0; i < queue.length; i++) {
      if (!queue[i].done) {
        idx = i;
        break;
      }
    }

    // All done -> session-complete (prototype waits 1400ms on a loading
    // screen; we navigate directly).
    if (idx == -1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.sessionComplete);
      });
      return Scaffold(
        backgroundColor: OmegaPalette.bg,
        body: Center(
          child: Text(l.ixLoadingText,
              style: Theme.of(context).textTheme.bodyMedium),
        ),
      );
    }

    final current = queue[idx];
    queueStore.currentIndex = idx;
    final c = _content(l, current.key);
    final ar = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: OmegaPalette.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
              child: Row(
                children: [
                  OmegaBackButton(onTap: () => context.go(Routes.home)),
                  const Spacer(),
                  // Queue dots (renderQueueDots)
                  Row(
                    children: [
                      for (var i = 0; i < queue.length; i++)
                        _QueueDot(done: queue[i].done, active: i == idx),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                children: [
                  FadeUp(
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [
                            OmegaPalette.primary.withValues(alpha: 0.12),
                            OmegaPalette.blue.withValues(alpha: 0.12),
                          ]),
                          border: Border.all(
                              color: OmegaPalette.primary.withValues(alpha: 0.25)),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(ar ? c.badge : c.badge.toUpperCase(),
                            style: TextStyle(
                                color: OmegaPalette.primary,
                                fontSize: ar ? 12 : 10.5,
                                letterSpacing: ar ? 0 : 0.6,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FadeUp(
                    delayMs: 80,
                    child: Center(child: ExerciseIllustration(current.key)),
                  ),
                  const SizedBox(height: 18),
                  FadeUp(
                    delayMs: 140,
                    child: Text(c.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: ar ? 25 : 26,
                            fontWeight: FontWeight.w800,
                            color: OmegaPalette.navy,
                            letterSpacing: ar ? 0 : -0.5,
                            height: 1.2)),
                  ),
                  const SizedBox(height: 6),
                  FadeUp(
                    delayMs: 180,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 300),
                        child: Text(c.sub,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: ar ? 14.5 : 13.5,
                                color: OmegaPalette.slate,
                                height: 1.55)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FadeUp(
                    delayMs: 220,
                    child: Row(
                      children: [
                        _MetaCard(
                            icon: Icons.schedule,
                            value: '${current.minutes} ${l.ixMin}',
                            label: l.ixDuration),
                        const SizedBox(width: 8),
                        _MetaCard(
                            icon: Icons.grid_view_rounded,
                            value: c.rounds,
                            label: l.ixRounds),
                        const SizedBox(width: 8),
                        _MetaCard(
                            icon: Icons.bolt_rounded,
                            value: l.ixAdaptive,
                            label: l.ixMode),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  FadeUp(
                    delayMs: 260,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: t.rMd,
                        border:
                            Border.all(color: OmegaPalette.border, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                              gradient: const LinearGradient(colors: [
                                OmegaPalette.warning,
                                Color(0xFFF59E0B)
                              ]),
                              boxShadow: [
                                BoxShadow(
                                    color: OmegaPalette.warning
                                        .withValues(alpha: 0.28),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4)),
                              ],
                            ),
                            child: const Icon(Icons.star_border_rounded,
                                size: 16, color: Colors.white),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(ar ? l.ixDifficulty : l.ixDifficulty.toUpperCase(),
                                    style: TextStyle(
                                        fontSize: ar ? 11.5 : 10.5,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: ar ? 0 : 0.3,
                                        color: OmegaPalette.slate)),
                                const SizedBox(height: 1),
                                Text('${l.ixLevel} 3',
                                    style: TextStyle(
                                        fontSize: ar ? 15 : 14,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: ar ? 0 : -0.2,
                                        color: OmegaPalette.navy)),
                              ],
                            ),
                          ),
                          for (var i = 0; i < 5; i++)
                            Container(
                              width: 10,
                              height: 10,
                              margin: const EdgeInsetsDirectional.only(start: 5),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: i < 3
                                    ? const LinearGradient(colors: [
                                        OmegaPalette.warning,
                                        Color(0xFFF59E0B)
                                      ])
                                    : null,
                                color: i < 3
                                    ? null
                                    : OmegaPalette.warning
                                        .withValues(alpha: 0.15),
                                boxShadow: i < 3
                                    ? [
                                        BoxShadow(
                                            color: OmegaPalette.warning
                                                .withValues(alpha: 0.5),
                                            blurRadius: 8)
                                      ]
                                    : null,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FlowSectionHead(l.ixSectionTitle, delayMs: 500),
                  const SizedBox(height: 10),
                  for (var i = 0; i < c.steps.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    FadeUp(
                      delayMs: 550 + i * 80,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: t.rLg,
                          border: Border.all(
                              color: OmegaPalette.border, width: 1.5),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                gradient: t.brandGradient,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                      color: OmegaPalette.primary
                                          .withValues(alpha: 0.28),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6)),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text('${i + 1}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(c.steps[i].title,
                                        style: TextStyle(
                                            fontSize: ar ? 14 : 13,
                                            fontWeight: FontWeight.w700,
                                            color: OmegaPalette.navy,
                                            height: 1.4)),
                                    const SizedBox(height: 3),
                                    Text(c.steps[i].hint,
                                        style: TextStyle(
                                            fontSize: ar ? 12.5 : 11.5,
                                            fontWeight: FontWeight.w500,
                                            color: OmegaPalette.slate,
                                            height: 1.5)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FadeUp(
                    delayMs: 800,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            OmegaPalette.purple.withValues(alpha: 0.08),
                            OmegaPalette.blue.withValues(alpha: 0.06),
                          ],
                        ),
                        borderRadius: t.rLg,
                        border: Border.all(
                            color: OmegaPalette.purple.withValues(alpha: 0.22),
                            width: 1.5),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                              gradient: const LinearGradient(colors: [
                                OmegaPalette.purple,
                                OmegaPalette.blue
                              ]),
                              boxShadow: [
                                BoxShadow(
                                    color: OmegaPalette.purple
                                        .withValues(alpha: 0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4)),
                              ],
                            ),
                            child: const Icon(Icons.lightbulb_outline_rounded,
                                size: 15, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(ar ? l.ixTipLabel : l.ixTipLabel.toUpperCase(),
                                    style: TextStyle(
                                        fontSize: ar ? 11.5 : 10.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: ar ? 0 : 0.5,
                                        color: OmegaPalette.purple)),
                                const SizedBox(height: 2),
                                Text(c.tip,
                                    style: TextStyle(
                                        fontSize: ar ? 13 : 12,
                                        fontWeight: FontWeight.w500,
                                        color: OmegaPalette.navy,
                                        height: 1.55)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: GradientButton(
                label: l.ixStartLabel,
                onPressed: () => context.go(Routes.exercisePlay),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaCard extends StatelessWidget {
  const _MetaCard(
      {required this.icon, required this.value, required this.label});
  final IconData icon;
  final String value, label;
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: context.tokens.rMd,
          border: Border.all(color: OmegaPalette.border, width: 1.5),
        ),
        child: Column(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                  color: OmegaPalette.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, size: 14, color: OmegaPalette.primary),
            ),
            const SizedBox(height: 6),
            Text(value,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: OmegaPalette.navy)),
            const SizedBox(height: 6),
            Text(ar ? label : label.toUpperCase(),
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: ar ? 10.5 : 9.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: ar ? 0 : 0.3,
                    color: OmegaPalette.slate)),
          ],
        ),
      ),
    );
  }
}

/// Queue dot of renderQueueDots: done is green with a glow, the active one is
/// a 22px gradient pill, the rest are faint teal.
class _QueueDot extends StatelessWidget {
  const _QueueDot({required this.done, required this.active});
  final bool done, active;
  @override
  Widget build(BuildContext context) {
    final glow = done
        ? OmegaPalette.success.withValues(alpha: 0.4)
        : OmegaPalette.primary.withValues(alpha: 0.4);
    return Container(
      width: active ? 22 : 8,
      height: 8,
      margin: const EdgeInsetsDirectional.only(start: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        gradient: active ? context.tokens.brandGradient : null,
        color: active
            ? null
            : done
                ? OmegaPalette.success
                : OmegaPalette.primary.withValues(alpha: 0.15),
        boxShadow: active || done
            ? [BoxShadow(color: glow, blurRadius: active ? 10 : 8)]
            : null,
      ),
    );
  }
}
