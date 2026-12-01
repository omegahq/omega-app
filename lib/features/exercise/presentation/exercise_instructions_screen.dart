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
import '../../home/presentation/widgets/home_cards.dart';
import '../../profile/data/profile_controller.dart';
import '../domain/exercise_models.dart';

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
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsetsDirectional.only(start: 6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: queue[i].done
                                ? OmegaPalette.success
                                : i == idx
                                    ? OmegaPalette.primary
                                    : OmegaPalette.border,
                          ),
                        ),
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
                          gradient: t.brandGradient,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(c.badge,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FadeUp(
                    delayMs: 80,
                    child: Center(
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: OmegaPalette.primary.withValues(alpha: 0.08),
                          border: Border.all(
                              color: OmegaPalette.primary.withValues(alpha: 0.25)),
                        ),
                        child: Icon(skillIcon(current.key),
                            size: 64, color: OmegaPalette.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FadeUp(
                    delayMs: 140,
                    child: Text(c.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 6),
                  FadeUp(
                    delayMs: 180,
                    child: Text(c.sub,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: OmegaPalette.slate)),
                  ),
                  const SizedBox(height: 18),
                  FadeUp(
                    delayMs: 220,
                    child: Row(
                      children: [
                        _MetaCard(
                            value: '${current.minutes} ${l.ixMin}',
                            label: l.ixDuration),
                        const SizedBox(width: 10),
                        _MetaCard(value: c.rounds, label: l.ixRounds),
                        const SizedBox(width: 10),
                        _MetaCard(value: l.ixAdaptive, label: l.ixMode),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  FadeUp(
                    delayMs: 260,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: OmegaPalette.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: OmegaPalette.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.ixDifficulty,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(color: OmegaPalette.slate)),
                                const SizedBox(height: 2),
                                Text('${l.ixLevel} 3',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                            fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              for (var i = 0; i < 5; i++)
                                Container(
                                  width: 8,
                                  height: 8,
                                  margin:
                                      const EdgeInsetsDirectional.only(start: 4),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: i < 3
                                        ? OmegaPalette.warning
                                        : OmegaPalette.border,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FlowSectionHead(l.ixSectionTitle, delayMs: 300),
                  const SizedBox(height: 10),
                  FadeUp(
                    delayMs: 340,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: OmegaPalette.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: OmegaPalette.border),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < c.steps.length; i++) ...[
                            if (i > 0) const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    gradient: t.brandGradient,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text('${i + 1}',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(c.steps[i].title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                  fontWeight:
                                                      FontWeight.w700)),
                                      const SizedBox(height: 2),
                                      Text(c.steps[i].hint,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                  color:
                                                      OmegaPalette.slate)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FadeUp(
                    delayMs: 380,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: OmegaPalette.warning.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: OmegaPalette.warning.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.lightbulb_outline_rounded,
                              color: OmegaPalette.warning, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.ixTipLabel,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                            fontWeight: FontWeight.w700)),
                                const SizedBox(height: 2),
                                Text(c.tip,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall),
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
  const _MetaCard({required this.value, required this.label});
  final String value, label;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: OmegaPalette.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: OmegaPalette.border),
        ),
        child: Column(
          children: [
            Text(value,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label,
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: OmegaPalette.slate)),
          ],
        ),
      ),
    );
  }
}
