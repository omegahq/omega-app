import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../home/presentation/widgets/home_cards.dart' show skillName;
import '../../profile/data/profile_controller.dart';
import '../domain/analysis.dart';
import 'widgets/flow_bits.dart';

LinearGradient _rankGradient(int rank) => LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: switch (rank) {
        1 => const [Color(0xFFEF4444), Color(0xFFFBBF24)],
        2 => const [Color(0xFFFBBF24), Color(0xFFF59E0B)],
        _ => const [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
      },
    );

/// personalized-plan.html
class PersonalizedPlanScreen extends ConsumerWidget {
  const PersonalizedPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = ref.watch(profileProvider);
    final plan = buildPriorities(p.skillScores,
        dailyMinutes: p.dailyMinutes, trainingDayCount: p.days.length);
    return FlowScaffold(
      back: () => context.go(Routes.cognitiveProfile),
      bottom: FlowButton(
        label: l.planNext,
        delayMs: 1150,
        // weekly-schedule is not ported yet: go home until it is.
        onPressed: () => context.go(Routes.home),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          Column(
            children: [
              FadeUp(
                delayMs: 100,
                dy: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      OmegaPalette.purple.withValues(alpha: 0.15),
                      OmegaPalette.blue.withValues(alpha: 0.12),
                    ]),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                        color: OmegaPalette.purple.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome,
                          size: 13, color: OmegaPalette.purple),
                      const SizedBox(width: 7),
                      Text(
                          Localizations.localeOf(context).languageCode == 'ar'
                              ? l.planBadge
                              : l.planBadge.toUpperCase(),
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: OmegaPalette.purple,
                              letterSpacing: 0.6)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FadeUp(
                delayMs: 250,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: Text(l.planTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: OmegaPalette.navy,
                          letterSpacing: -0.4,
                          height: 1.25)),
                ),
              ),
              const SizedBox(height: 12),
              FadeUp(
                delayMs: 400,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: Text(l.planDesc,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 13,
                          color: OmegaPalette.slate,
                          height: 1.6)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FlowSectionHead(l.planSection, delayMs: 550),
          const SizedBox(height: 16),
          for (var i = 0; i < plan.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _PriorityCard(item: plan[i], delayMs: 650 + i * 150),
          ],
        ],
      ),
    );
  }
}

class _PriorityCard extends StatelessWidget {
  const _PriorityCard({required this.item, required this.delayMs});
  final Priority item;
  final int delayMs;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final band = bandOf(item.score);
    final reason = switch (band) {
      Band.high => l.planReasonHigh,
      Band.mid => l.planReasonMid,
      Band.low => l.planReasonLow,
    };
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return FadeUp(
      delayMs: delayMs,
      durationMs: 550,
      dy: 18,
      child: ClipRRect(
        borderRadius: t.rXl,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: t.rXl,
            border: Border.all(color: OmegaPalette.border, width: 1.5),
          ),
          child: Column(
            children: [
              Container(
                  height: 4,
                  decoration:
                      BoxDecoration(gradient: _rankGradient(item.rank))),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            gradient: _rankGradient(item.rank),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                  color: OmegaPalette.navy
                                      .withValues(alpha: 0.12),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6)),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('${item.rank}',
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1)),
                              Text(
                                  ar
                                      ? l.planPriority
                                      : l.planPriority.toUpperCase(),
                                  style: const TextStyle(
                                      fontSize: 7.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: 0.5)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(skillName(l, item.skill),
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: OmegaPalette.navy,
                                      letterSpacing: -0.2)),
                              const SizedBox(height: 3),
                              Text(l.planCurrent,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: OmegaPalette.slate)),
                            ],
                          ),
                        ),
                        Text('${item.score}%',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: bandColor(band),
                                letterSpacing: -0.4)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: OmegaPalette.primary.withValues(alpha: 0.04),
                        borderRadius: t.rMd,
                        border: Border.all(
                            color:
                                OmegaPalette.primary.withValues(alpha: 0.15)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 1),
                            child: Icon(Icons.info_outline,
                                size: 14, color: OmegaPalette.primary),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(reason,
                                style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: OmegaPalette.navy,
                                    height: 1.5)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                            child: _Stat(Icons.calendar_today_outlined,
                                l.planPerWeek('${item.sessions}'))),
                        const SizedBox(width: 8),
                        Expanded(
                            child: _Stat(Icons.schedule,
                                l.planMin('${item.minutes}'))),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.text);
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: context.tokens.rMd,
          border: Border.all(color: OmegaPalette.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 13, color: OmegaPalette.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(text,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: OmegaPalette.navy)),
            ),
          ],
        ),
      );
}
