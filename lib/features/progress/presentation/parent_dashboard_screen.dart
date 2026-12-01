import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/top_bar.dart';
import '../../ai_analysis/domain/analysis.dart';
import '../../ai_analysis/presentation/widgets/flow_bits.dart';
import '../../home/domain/session_plan.dart';
import '../../home/presentation/widgets/home_cards.dart';
import '../../profile/data/profile_controller.dart';
import '../../schedule/domain/week_schedule.dart';
import '../data/progress_provider.dart';
import '../domain/progress_data.dart';

/// Port of parent-dashboard.html, backed by real data: the prototype uses a
/// legacy `memento_*` storage namespace and simulated stats; here the stats
/// come from the subject's exercise sessions and their training days. Shows
/// the currently selected person (caregiver) or the owner (myself).
class ParentDashboardScreen extends ConsumerWidget {
  const ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final sessions = ref.watch(progressSessionsProvider);

    return Scaffold(
      backgroundColor: OmegaPalette.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
            child: Row(children: [
              OmegaBackButton(onTap: () => context.go(Routes.home)),
            ]),
          ),
          Expanded(
            child: sessions.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => _body(context, ref, l, const []),
              data: (rows) => _body(context, ref, l, rows),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, AppLocalizations l,
      List<SessionRow> rows) {
    final t = context.tokens;
    final profile = ref.watch(profileProvider);
    final person = profile.currentPerson;
    final name = person?.name ?? profile.userName;
    final rawAge = person != null ? person.age : profile.age;
    final age = rawAge != null && rawAge > 0 ? rawAge : null;
    final data = computeProgress(rows, weeks: 0);
    final trainingDays = daysFor(profile);
    final plan = buildPriorities(profile.skillScores,
        dailyMinutes: profile.activeDailyMinutes,
        trainingDayCount: trainingDays.length);
    final week = buildSchedule(plan: plan, trainingDays: trainingDays);

    // This week: per-day status from training days + real sessions.
    final now = DateTime.now();
    final todayIdx = now.weekday % 7; // Sunday = 0
    final weekStart =
        DateTime(now.year, now.month, now.day).subtract(Duration(days: todayIdx));
    final sessionDays = <int>{
      for (final r in rows)
        if (!r.playedAt.isBefore(weekStart)) r.playedAt.weekday % 7,
    };

    final completed = sessionDays.length;
    final missed = [
      for (final d in week.days)
        if (!d.isRest && d.index < todayIdx && !sessionDays.contains(d.index)) d,
    ].length;
    final avgAccuracy = data.skills.isEmpty
        ? 0
        : (data.skills.fold<int>(0, (a, s) => a + s.current) /
                data.skills.length)
            .round();
    final insight = avgAccuracy >= 70
        ? l.pdInsightHigh
        : avgAccuracy >= 50
            ? l.pdInsightMid
            : l.pdInsightLow;
    final dayNames = [
      l.pdDay0, l.pdDay1, l.pdDay2, l.pdDay3, l.pdDay4, l.pdDay5, l.pdDay6,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        FadeUp(
          child: Center(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                gradient: t.brandGradient,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(l.pdParentBadge,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        FadeUp(
          delayMs: 80,
          child: Row(children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: t.brandGradient,
              ),
              alignment: Alignment.center,
              child: Text(
                  name.isNotEmpty ? name.characters.first.toUpperCase() : '?',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900)),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              Text(
                  [
                    if (age != null) '$age ${l.pdYears}',
                    '${l.pdLevel} ${levelFromAccuracy(avgAccuracy)}',
                  ].join(' · '),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: OmegaPalette.slate)),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        FadeUp(
          delayMs: 140,
          child: Row(children: [
            _dashStat(context, Icons.check_circle_outline_rounded,
                OmegaPalette.success, l.pdStatCompletedLabel, '$completed'),
            const SizedBox(width: 10),
            _dashStat(context, Icons.cancel_outlined, OmegaPalette.error,
                l.pdStatMissedLabel, '$missed'),
          ]),
        ),
        const SizedBox(height: 10),
        FadeUp(
          delayMs: 180,
          child: Row(children: [
            _dashStat(context, Icons.local_fire_department_rounded,
                OmegaPalette.warning, l.pdStatStreakLabel, '${data.streak}'),
            const SizedBox(width: 10),
            _dashStat(context, Icons.track_changes_rounded, OmegaPalette.blue,
                l.pdStatAccuracyLabel, '$avgAccuracy%'),
          ]),
        ),
        const SizedBox(height: 18),
        FlowSectionHead(l.pdSkillsSectionTitle, delayMs: 220),
        const SizedBox(height: 10),
        FadeUp(
          delayMs: 240,
          child: Container(
            decoration: BoxDecoration(
              color: OmegaPalette.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: OmegaPalette.border),
            ),
            child: data.skills.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(l.pgNoHistory,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: OmegaPalette.slate)),
                  )
                : Column(children: [
                    for (var i = 0; i < data.skills.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: OmegaPalette.border),
                      _dashSkill(context, l, data.skills[i]),
                    ],
                  ]),
          ),
        ),
        const SizedBox(height: 18),
        FlowSectionHead(l.pdScheduleSectionTitle, delayMs: 280),
        const SizedBox(height: 10),
        FadeUp(
          delayMs: 300,
          child: Container(
            decoration: BoxDecoration(
              color: OmegaPalette.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: OmegaPalette.border),
            ),
            child: Column(children: [
              for (var i = 0; i < week.days.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: OmegaPalette.border),
                _dayRow(context, l, week.days[i], dayNames[week.days[i].index],
                    todayIdx, sessionDays),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 16),
        FadeUp(
          delayMs: 340,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: t.brandGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child:
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.auto_awesome_rounded,
                  color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.pdAiLabel,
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
                                  color:
                                      Colors.white.withValues(alpha: 0.92))),
                    ]),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _dashStat(BuildContext context, IconData icon, Color color,
      String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: OmegaPalette.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: OmegaPalette.border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(label,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: OmegaPalette.slate)),
          ]),
          const SizedBox(height: 6),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w900)),
        ]),
      ),
    );
  }

  Widget _dashSkill(BuildContext context, AppLocalizations l, SkillProgress s) {
    final color = s.current >= 70
        ? OmegaPalette.success
        : s.current >= 40
            ? OmegaPalette.warning
            : OmegaPalette.error;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(children: [
        Icon(skillIcon(s.key), size: 20, color: OmegaPalette.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(skillName(l, s.key),
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ),
        SizedBox(
          width: 90,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: s.current.clamp(0, 100) / 100,
              minHeight: 6,
              color: color,
              backgroundColor: OmegaPalette.border,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('${s.current}%',
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: color, fontWeight: FontWeight.w800)),
      ]),
    );
  }

  Widget _dayRow(BuildContext context, AppLocalizations l, DayPlan day,
      String dayName, int todayIdx, Set<int> sessionDays) {
    final String status;
    final Color color;
    if (day.isRest) {
      status = l.pdRest;
      color = OmegaPalette.slate;
    } else if (sessionDays.contains(day.index)) {
      status = l.pdDone;
      color = OmegaPalette.success;
    } else if (day.index < todayIdx) {
      status = l.pdMissed;
      color = OmegaPalette.error;
    } else {
      status = day.index == todayIdx ? l.pdToday : l.pdUpcoming;
      color = OmegaPalette.blue;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(children: [
        SizedBox(
            width: 64,
            child: Text(dayName,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: day.index == todayIdx
                        ? OmegaPalette.primary
                        : OmegaPalette.navy))),
        Expanded(
          child: Text(
            day.sessions.map((s) => skillName(l, s.skill)).join(', '),
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: OmegaPalette.slate),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(status,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color, fontWeight: FontWeight.w800)),
        ),
      ]),
    );
  }
}
