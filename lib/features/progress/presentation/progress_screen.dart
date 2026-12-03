import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/top_bar.dart';
import '../../ai_analysis/presentation/widgets/flow_bits.dart';
import '../../home/presentation/widgets/home_cards.dart';
import '../data/progress_provider.dart';
import '../domain/progress_data.dart';
import '../../demo/data/demo_mode.dart';
import '../../demo/data/demo_data.dart';

/// Port of progress.html. The prototype ships hardcoded sample data; this
/// screen computes everything from real exercise sessions (remote
/// exercise_sessions, local omega_session_log offline).
class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  int _weeks = 4; // 4 | 8 | 0 (all time)

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sessions = ref.watch(progressSessionsProvider);
    final demo = ref.watch(demoModeActiveProvider);

    return Scaffold(
      backgroundColor: OmegaPalette.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
              child: Row(children: [
                OmegaBackButton(onTap: () => context.go(Routes.home)),
              ]),
            ),
            Expanded(
              child: sessions.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (_, __) => _body(context, l, ProgressData.empty),
                data: (rows) => _body(
                    context,
                    l,
                    demo
                        ? demoProgressData()
                        : computeProgress(rows, weeks: _weeks)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l, ProgressData d) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    // A plain scroll view, not a ListView: the FadeUp rows must not be
    // disposed and rebuilt (replaying the animation) when scrolled away.
    return SingleChildScrollView(
      key: const Key('progressScroll'),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FadeUp(
            delayMs: 100,
            durationMs: 500,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShaderMask(
                    shaderCallback: (r) =>
                        context.tokens.textGradient.createShader(r),
                    blendMode: BlendMode.srcIn,
                    child: Text(l.pgPageTitle,
                        key: const Key('pgTitle'),
                        style: TextStyle(
                            fontSize: ar ? 23 : 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: ar ? 0 : -0.5,
                            height: 1.15,
                            color: Colors.white)),
                  ),
                  const SizedBox(height: 4),
                  Text(l.pgPageSub,
                      style: TextStyle(
                          fontSize: ar ? 14 : 13,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                          color: OmegaPalette.slate)),
                ]),
          ),
          const SizedBox(height: 14),
          FadeUp(
              delayMs: 200,
              durationMs: 500,
              child: _PeriodTabs(
                labels: [l.pgTab4w, l.pgTab8w, l.pgTabAll],
                active: _weeks == 4 ? 0 : _weeks == 8 ? 1 : 2,
                onChanged: (i) => setState(() => _weeks = const [4, 8, 0][i]),
              )),
          const SizedBox(height: 14),
          FadeUp(delayMs: 300, durationMs: 500, child: _stats(context, l, d)),
          if (d.dailyAccuracy.any((v) => v != null)) ...[
            const SizedBox(height: 18),
            FlowSectionHead(l.pgDailyChartTitle, delayMs: 350),
            const SizedBox(height: 10),
            FadeUp(
              delayMs: 450,
              durationMs: 500,
              child: _ChartCard(
                  key: const Key('dailyChart'),
                  values: d.dailyAccuracy,
                  labels: _dayLabels(context, d.dailyAccuracy.length),
                  ar: ar),
            ),
          ],
          if (d.weeklyAccuracy.isNotEmpty) ...[
            const SizedBox(height: 18),
            FlowSectionHead(l.pgChartSectionTitle, delayMs: 400),
            const SizedBox(height: 10),
            FadeUp(
              delayMs: 500,
              durationMs: 500,
              child: _ChartCard(
                  key: const Key('chartCard'),
                  values: d.weeklyAccuracy,
                  labels: [
                    for (var i = 0; i < d.weeklyAccuracy.length; i++)
                      '${l.pgWeekLabel} ${i + 1}'
                  ],
                  ar: ar),
            ),
          ],
          if (d.skills.isNotEmpty) ...[
            const SizedBox(height: 18),
            FlowSectionHead(l.pgInsightsSectionTitle, delayMs: 550),
            const SizedBox(height: 10),
            FadeUp(
                delayMs: 650,
                durationMs: 500,
                child: _insights(context, l, d, ar)),
            const SizedBox(height: 18),
            FlowSectionHead(l.pgSkillsSectionTitle, delayMs: 700),
            const SizedBox(height: 10),
            FadeUp(
              delayMs: 800,
              durationMs: 500,
              child: Column(children: [
                for (var i = 0; i < d.skills.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _skillRow(context, l, d.skills[i], ar),
                ],
              ]),
            ),
          ],
          const SizedBox(height: 18),
          FlowSectionHead(l.pgHistorySectionTitle, delayMs: 850),
          const SizedBox(height: 10),
          FadeUp(
            delayMs: 950,
            durationMs: 500,
            child: d.history.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(l.pgNoHistory,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 12.5, color: OmegaPalette.slate)),
                  )
                : Column(children: [
                    for (var i = 0; i < d.history.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      _historyRow(context, l, d.history[i], ar),
                    ],
                  ]),
          ),
          const SizedBox(height: 16),
          FadeUp(
            delayMs: 1100,
            durationMs: 500,
            child: _ReassessCard(
              title: l.pgReassessTitle,
              sub: l.pgReassessSub,
              button: l.pgReassessBtn,
              ar: ar,
              onTap: () => context.push(Routes.assessmentIntro),
            ),
          ),
        ],
      ),
    );
  }

  /// Short weekday names for the last [n] days, today last.
  List<String> _dayLabels(BuildContext context, int n) {
    final locale = Localizations.localeOf(context).toString();
    final today = DateTime.now();
    return [
      for (var i = n - 1; i >= 0; i--)
        DateFormat.E(locale).format(
            DateTime(today.year, today.month, today.day - i, 12)),
    ];
  }

  Widget _stats(BuildContext context, AppLocalizations l, ProgressData d) {
    final imp = d.avgImprove;
    final cards = [
      _StatCard(
          key: const Key('stat1'),
          bar: const LinearGradient(
              colors: [Color(0xFF0E9487), Color(0xFF2EC4B6), Color(0xFF3B82F6)],
              stops: [0, 0.45, 1],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          iconGradient: const [Color(0xFF0E9487), Color(0xFF2EC4B6)],
          icon: Icons.calendar_today_rounded,
          label: l.pgStatSessionsLabel,
          value: '${d.totalSessions}'),
      _StatCard(
          key: const Key('stat2'),
          bar: const LinearGradient(
              colors: [Color(0xFF22C55E), Color(0xFF4ADE80)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          iconGradient: const [Color(0xFF22C55E), Color(0xFF4ADE80)],
          icon: Icons.schedule_rounded,
          label: l.pgStatTimeLabel,
          value: '${d.totalMinutes}',
          unit: l.pgStatTimeUnit),
      _StatCard(
          key: const Key('stat3'),
          bar: const LinearGradient(
              colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          iconGradient: const [Color(0xFFFBBF24), Color(0xFFF59E0B)],
          icon: Icons.trending_up_rounded,
          label: l.pgStatImproveLabel,
          value: '${imp >= 0 ? '+' : ''}$imp',
          unit: '%',
          valueColor: imp >= 0 ? OmegaPalette.success : OmegaPalette.error),
      _StatCard(
          key: const Key('stat4'),
          bar: const LinearGradient(
              colors: [Color(0xFFEF4444), Color(0xFFFBBF24), Color(0xFFF59E0B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          iconGradient: const [Color(0xFFEF4444), Color(0xFFF59E0B)],
          icon: Icons.star_border_rounded,
          label: l.pgStatStreakLabel,
          value: '${d.streak}'),
    ];
    return Column(children: [
      IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: cards[0]),
        const SizedBox(width: 10),
        Expanded(child: cards[1]),
      ])),
      const SizedBox(height: 10),
      IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: cards[2]),
        const SizedBox(width: 10),
        Expanded(child: cards[3]),
      ])),
    ]);
  }

  Widget _insights(
      BuildContext context, AppLocalizations l, ProgressData d, bool ar) {
    final sorted = [...d.skills]..sort((a, b) => b.current.compareTo(a.current));
    final best = sorted.first;
    final worst = sorted.last;
    final byImprove = [...d.skills]..sort((a, b) => b.diff.compareTo(a.diff));
    final improved = byImprove.first;
    const green = Color(0xFF22C55E), amber = Color(0xFFFBBF24);
    final cards = [
      _InsightCard(
        key: const Key('insStreak'),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(18)),
          gradient: LinearGradient(
              colors: [Color(0xFFEF4444), Color(0xFFFBBF24), Color(0xFFF59E0B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
        ),
        iconBg: Colors.white.withValues(alpha: 0.25),
        icon: Icons.star_border_rounded,
        value: '${d.streak}',
        label: l.pgInsStreak,
        sub: '',
        light: true,
        ar: ar,
      ),
      _InsightCard(
        key: const Key('insBest'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
              colors: [green.withValues(alpha: 0.14), green.withValues(alpha: 0.06)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          border: Border.all(color: green.withValues(alpha: 0.28), width: 1.5),
        ),
        iconGradient: const [Color(0xFF22C55E), Color(0xFF4ADE80)],
        icon: Icons.check_rounded,
        value: '${best.current}%',
        label: l.pgInsBest,
        sub: skillName(l, best.key),
        ar: ar,
      ),
      _InsightCard(
        key: const Key('insWeak'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
              colors: [amber.withValues(alpha: 0.14), amber.withValues(alpha: 0.06)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          border: Border.all(color: amber.withValues(alpha: 0.28), width: 1.5),
        ),
        iconGradient: const [Color(0xFFFBBF24), Color(0xFFF59E0B)],
        icon: Icons.error_outline_rounded,
        value: '${worst.current}%',
        label: l.pgInsWeak,
        sub: skillName(l, worst.key),
        ar: ar,
      ),
      _InsightCard(
        key: const Key('insImproved'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(colors: [
            const Color(0xFF8B5CF6).withValues(alpha: 0.14),
            const Color(0xFF3B82F6).withValues(alpha: 0.08)
          ], begin: Alignment.topLeft, end: Alignment.bottomRight),
          border: Border.all(
              color: const Color(0xFF8B5CF6).withValues(alpha: 0.28),
              width: 1.5),
        ),
        iconGradient: const [
          Color(0xFF0E9487),
          Color(0xFF2EC4B6),
          Color(0xFF3B82F6)
        ],
        icon: Icons.keyboard_arrow_up_rounded,
        value: '${improved.diff >= 0 ? '+' : ''}${improved.diff}%',
        label: l.pgInsImproved,
        sub: skillName(l, improved.key),
        ar: ar,
      ),
    ];
    return Column(children: [
      IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: cards[0]),
        const SizedBox(width: 10),
        Expanded(child: cards[1]),
      ])),
      const SizedBox(height: 10),
      IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: cards[2]),
        const SizedBox(width: 10),
        Expanded(child: cards[3]),
      ])),
    ]);
  }

  static const _skillGradients = <String, List<Color>>{
    'memory': [Color(0xFF0E9487), Color(0xFF2EC4B6)],
    'attention': [Color(0xFFEF4444), Color(0xFFFBBF24)],
    'problem': [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
    'visual': [Color(0xFF2EC4B6), Color(0xFF8B5CF6)],
    'reasoning': [Color(0xFF3B82F6), Color(0xFFEC4899)],
  };

  Widget _skillRow(
      BuildContext context, AppLocalizations l, SkillProgress s, bool ar) {
    final up = s.diff > 3, down = s.diff < -3;
    final color = up
        ? OmegaPalette.success
        : down
            ? OmegaPalette.error
            : OmegaPalette.slate;
    return Container(
      key: Key('skill_${s.key}'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: context.tokens.rLg,
        border: Border.all(color: OmegaPalette.border, width: 1.5),
      ),
      child: Column(children: [
        Row(children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              gradient: LinearGradient(
                  colors: _skillGradients[s.key] ??
                      _skillGradients['reasoning']!,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
            ),
            child: Icon(skillIcon(s.key), size: 15, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(skillName(l, s.key),
                style: TextStyle(
                    fontSize: ar ? 13.5 : 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: ar ? 0 : 0.1,
                    color: OmegaPalette.navy)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(
                  up
                      ? Icons.keyboard_arrow_up_rounded
                      : down
                          ? Icons.keyboard_arrow_down_rounded
                          : Icons.remove_rounded,
                  size: 10,
                  color: color),
              const SizedBox(width: 3),
              Text('${s.diff > 0 ? '+' : ''}${s.diff}%',
                  style: TextStyle(
                      fontSize: ar ? 11.5 : 10.5,
                      fontWeight: FontWeight.w700,
                      color: color,
                      fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
          ),
        ]),
        const SizedBox(height: 8),
        _SkillBar(label: l.pgFirstLabel, value: s.first, current: false, ar: ar),
        const SizedBox(height: 4),
        _SkillBar(label: l.pgCurrentLabel, value: s.current, current: true, ar: ar),
      ]),
    );
  }

  Widget _historyRow(BuildContext context, AppLocalizations l, HistoryItem h,
      bool ar) {
    final label = h.daysAgo == 0
        ? l.pgToday
        : h.daysAgo == 1
            ? l.pgYesterday
            : '${h.daysAgo} ${l.pgDaysAgo}';
    final color = h.accuracy >= 70
        ? OmegaPalette.success
        : h.accuracy >= 40
            ? OmegaPalette.warning
            : OmegaPalette.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: context.tokens.rMd,
        border: Border.all(color: OmegaPalette.border, width: 1.5),
      ),
      child: Row(children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: context.tokens.brandGradient,
            boxShadow: [
              BoxShadow(
                  color: OmegaPalette.primary.withValues(alpha: 0.4),
                  blurRadius: 6),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label,
              style: TextStyle(
                  fontSize: ar ? 13 : 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: ar ? 0 : 0.1,
                  color: OmegaPalette.navy)),
        ),
        Text('${h.exercises} ${l.pgExercises} · ${h.minutes} ${l.pgStatTimeUnit}',
            style: TextStyle(
                fontSize: ar ? 11.5 : 10.5,
                fontWeight: FontWeight.w600,
                color: OmegaPalette.slate,
                fontFeatures: const [FontFeature.tabularFigures()])),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text('${h.accuracy}%',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()])),
        ),
      ]),
    );
  }
}

/// .period-tabs: faint teal pill with a gradient indicator that slides.
class _PeriodTabs extends StatelessWidget {
  const _PeriodTabs(
      {required this.labels, required this.active, required this.onChanged});
  final List<String> labels;
  final int active;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      key: const Key('periodTabs'),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: OmegaPalette.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Stack(children: [
        Positioned.fill(
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 400),
            curve: const Cubic(0.65, 0, 0.35, 1),
            alignment: AlignmentDirectional(-1.0 + active, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / 3,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  gradient: context.tokens.brandGradient,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                        color: OmegaPalette.primary.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6)),
                  ],
                ),
              ),
            ),
          ),
        ),
        Row(children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                key: Key('periodTab$i'),
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: ar ? 13 : 12,
                        fontWeight: FontWeight.w600,
                        color:
                            i == active ? Colors.white : OmegaPalette.slate),
                    child: Text(labels[i], textAlign: TextAlign.center),
                  ),
                ),
              ),
            ),
        ]),
      ]),
    );
  }
}

/// .stat-card: white, 1.5px border, 3px gradient bar on the start edge.
class _StatCard extends StatelessWidget {
  const _StatCard({
    super.key,
    required this.bar,
    required this.iconGradient,
    required this.icon,
    required this.label,
    required this.value,
    this.unit,
    this.valueColor,
  });
  final Gradient bar;
  final List<Color> iconGradient;
  final IconData icon;
  final String label, value;
  final String? unit;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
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
          child: DecoratedBox(decoration: BoxDecoration(gradient: bar)),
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
                      borderRadius: BorderRadius.circular(8),
                      gradient: LinearGradient(
                          colors: iconGradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight),
                    ),
                    child: Icon(icon, size: 13, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(ar ? label : label.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: ar ? 11 : 10,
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
                      Text(value,
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              height: 1,
                              color: valueColor ?? OmegaPalette.navy,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ])),
                      if (unit != null) ...[
                        const SizedBox(width: 3),
                        Text(unit!,
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: OmegaPalette.slate)),
                      ],
                    ]),
              ]),
        ),
      ]),
    );
  }
}

/// .insight-card: tinted gradient card, 26px icon tile, value, label, sub.
class _InsightCard extends StatelessWidget {
  const _InsightCard({
    super.key,
    required this.decoration,
    required this.icon,
    required this.value,
    required this.label,
    required this.sub,
    required this.ar,
    this.iconGradient,
    this.iconBg,
    this.light = false,
  });
  final BoxDecoration decoration;
  final IconData icon;
  final String value, label, sub;
  final bool ar, light;
  final List<Color>? iconGradient;
  final Color? iconBg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: decoration,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: iconBg,
            gradient: iconGradient == null
                ? null
                : LinearGradient(
                    colors: iconGradient!,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
          ),
          child: Icon(icon, size: 14, color: Colors.white),
        ),
        const SizedBox(height: 6),
        Text(value,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                height: 1.1,
                color: light ? Colors.white : OmegaPalette.navy,
                fontFeatures: const [FontFeature.tabularFigures()])),
        const SizedBox(height: 6),
        Text(ar ? label : label.toUpperCase(),
            style: TextStyle(
                fontSize: ar ? 10.5 : 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: ar ? 0 : 0.4,
                height: 1.2,
                color: light
                    ? Colors.white.withValues(alpha: 0.9)
                    : OmegaPalette.slate)),
        if (sub.isNotEmpty) ...[
          const SizedBox(height: 7),
          Text(sub,
              style: TextStyle(
                  fontSize: ar ? 11.5 : 10.5,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: OmegaPalette.slate)),
        ],
      ]),
    );
  }
}

/// .skill-bar-row: label, 6px track, value. The fill grows from 0 about a
/// second after the row appears, like the prototype's delayed transition.
class _SkillBar extends StatefulWidget {
  const _SkillBar(
      {required this.label,
      required this.value,
      required this.current,
      required this.ar});
  final String label;
  final int value;
  final bool current, ar;
  @override
  State<_SkillBar> createState() => _SkillBarState();
}

class _SkillBarState extends State<_SkillBar> {
  bool _go = false;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _go = true);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.value.clamp(0, 100) / 100;
    return Row(children: [
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44),
        child: Text(widget.ar ? widget.label : widget.label.toUpperCase(),
            style: TextStyle(
                fontSize: widget.ar ? 10.5 : 9.5,
                fontWeight: FontWeight.w600,
                letterSpacing: widget.ar ? 0 : 0.3,
                color: OmegaPalette.slate)),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Container(
          height: 6,
          decoration: BoxDecoration(
            color: OmegaPalette.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(999),
          ),
          clipBehavior: Clip.antiAlias,
          alignment: AlignmentDirectional.centerStart,
          child: AnimatedFractionallySizedBox(
            duration: const Duration(milliseconds: 1200),
            curve: const Cubic(0.65, 0, 0.35, 1),
            widthFactor: _go ? f : 0,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: widget.current
                    ? null
                    : OmegaPalette.slate.withValues(alpha: 0.25),
                gradient: widget.current ? context.tokens.brandGradient : null,
                boxShadow: widget.current
                    ? [
                        BoxShadow(
                            color: OmegaPalette.primary.withValues(alpha: 0.3),
                            blurRadius: 8)
                      ]
                    : null,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 32),
        child: Text('${widget.value}%',
            textAlign: TextAlign.end,
            style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: OmegaPalette.navy,
                fontFeatures: [FontFeature.tabularFigures()])),
      ),
    ]);
  }
}

/// .chart-card: xl radius, 4px gradient bar on top, animated line chart.
class _ChartCard extends StatefulWidget {
  const _ChartCard(
      {super.key,
      required this.values,
      required this.labels,
      required this.ar});

  /// One value per point; null is an empty period (a gap in the line).
  final List<int?> values;
  final List<String> labels;
  final bool ar;
  @override
  State<_ChartCard> createState() => _ChartCardState();
}

class _ChartCardState extends State<_ChartCard>
    with SingleTickerProviderStateMixin {
  // 0.5 s fade-in delay of the card + 2.6 s of chart animation.
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3200))
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: context.tokens.rXl,
        border: Border.all(color: OmegaPalette.border, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 4,
          child: DecoratedBox(
              decoration: BoxDecoration(gradient: context.tokens.brandGradient)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
          child: Column(children: [
            const SizedBox(height: 4),
            SizedBox(
              height: 140,
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, __) => CustomPaint(
                  size: Size.infinite,
                  painter: _ChartPainter(widget.values, _c.value * 3.2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
              child: Row(children: [
                for (var i = 0; i < widget.labels.length; i++)
                  Expanded(
                    child: Text(widget.labels[i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: widget.ar ? 10.5 : 9.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: widget.ar ? 0 : 0.3,
                            color: OmegaPalette.slate)),
                  ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _ReassessCard extends StatefulWidget {
  const _ReassessCard(
      {required this.title,
      required this.sub,
      required this.button,
      required this.ar,
      required this.onTap});
  final String title, sub, button;
  final bool ar;
  final VoidCallback onTap;
  @override
  State<_ReassessCard> createState() => _ReassessCardState();
}

class _ReassessCardState extends State<_ReassessCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer = AnimationController(
      vsync: this, duration: const Duration(seconds: 3))
    ..repeat();

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF8B5CF6);
    return Container(
      key: const Key('reassessCard'),
      decoration: BoxDecoration(
        borderRadius: context.tokens.rLg,
        gradient: LinearGradient(colors: [
          purple.withValues(alpha: 0.12),
          const Color(0xFF3B82F6).withValues(alpha: 0.08)
        ], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: purple.withValues(alpha: 0.28), width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        // shimmer: a soft white band sweeping across every 3 s
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _shimmer,
              builder: (_, __) => FractionallySizedBox(
                alignment: Alignment(-3 + 4.5 * _shimmer.value, 0),
                widthFactor: 0.6,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Color(0x00FFFFFF),
                      Color(0x66FFFFFF),
                      Color(0x00FFFFFF)
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: context.tokens.brandGradient,
                boxShadow: [
                  BoxShadow(
                      color: purple.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6)),
                ],
              ),
              child: const Icon(Icons.sync_rounded, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title,
                        style: TextStyle(
                            fontSize: widget.ar ? 14 : 13,
                            fontWeight: FontWeight.w700,
                            color: OmegaPalette.navy)),
                    const SizedBox(height: 2),
                    Text(widget.sub,
                        style: TextStyle(
                            fontSize: widget.ar ? 12 : 11,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                            color: OmegaPalette.slate)),
                  ]),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              key: const Key('reassessBtn'),
              onTap: widget.onTap,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: context.tokens.brandGradient,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                        color: OmegaPalette.primary.withValues(alpha: 0.3),
                        blurRadius: 14,
                        offset: const Offset(0, 6)),
                  ],
                ),
                child: Text(widget.button,
                    style: TextStyle(
                        fontSize: widget.ar ? 12 : 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: widget.ar ? 0 : 0.3,
                        color: Colors.white)),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

/// The prototype's chart SVG (viewBox 300x140, stretched to the card width):
/// dashed grid, area fill, gradient line that draws itself, dots that pop in,
/// then the value labels. [t] is seconds since the card appeared.
class _ChartPainter extends CustomPainter {
  _ChartPainter(this.values, this.t);
  final List<int?> values;
  final double t;

  static double _ease(double v) => const Cubic(0.65, 0, 0.35, 1).transform(v.clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 20.0, padY = 20.0;
    final sx = size.width / 300, sy = size.height / 140;
    Offset pt(double x, double y) => Offset(x * sx, y * sy);

    // grid: dashed, 5 rows
    final grid = Paint()
      ..color = OmegaPalette.primary.withValues(alpha: 0.08)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (var i = 0; i <= 4; i++) {
      final y = padY + (i / 4) * (140 - padY * 2);
      var x = padX;
      while (x < 300 - padX) {
        canvas.drawLine(pt(x, y), pt(math.min(x + 3, 300 - padX), y), grid);
        x += 7;
      }
    }
    if (values.isEmpty) return;

    final n = values.length;
    final stepX = n == 1 ? 0.0 : (300 - padX * 2) / (n - 1);
    final pts = <Offset?>[
      for (var i = 0; i < n; i++)
        values[i] == null
            ? null
            : pt(
                n == 1 ? 150 : padX + i * stepX,
                140 -
                    padY -
                    (values[i]!.clamp(0, 100) / 100) * (140 - padY * 2),
              ),
    ];
    final baseY = (140 - padY) * sy;

    // Runs of consecutive non-empty periods. An empty period breaks the
    // line; a run of one is just a dot.
    final runs = <List<Offset>>[];
    var cur = <Offset>[];
    for (final p in pts) {
      if (p == null) {
        if (cur.isNotEmpty) runs.add(cur);
        cur = <Offset>[];
      } else {
        cur.add(p);
      }
    }
    if (cur.isNotEmpty) runs.add(cur);

    // area: fades in at 1.8 s (0.8 s)
    final areaT = ((t - 1.3) / 0.8).clamp(0.0, 1.0);
    if (areaT > 0) {
      final areaPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            OmegaPalette.primary.withValues(alpha: 0.22 * areaT),
            OmegaPalette.primary.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      for (final run in runs) {
        if (run.length < 2) continue;
        final area = Path()
          ..moveTo(run.first.dx, baseY)
          ..addPolygon(run, false)
          ..lineTo(run.last.dx, baseY)
          ..close();
        canvas.drawPath(area, areaPaint);
      }
    }

    final lineShader = const LinearGradient(colors: [
      Color(0xFF0E9487),
      Color(0xFF3B82F6),
      Color(0xFF8B5CF6),
    ]).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    // line: draws over 1.6 s from 0.2 s
    final lineT = _ease((t - 0.2) / 1.6);
    if (lineT > 0) {
      final full = Path();
      for (final run in runs) {
        if (run.length >= 2) full.addPolygon(run, false);
      }
      final partial = Path();
      for (final m in full.computeMetrics()) {
        partial.addPath(m.extractPath(0, m.length * lineT), Offset.zero);
      }
      canvas.drawPath(
          partial,
          Paint()
            ..shader = lineShader
            ..strokeWidth = 2.8
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round);
    }

    // dots pop in 0.2 s apart starting 0.3 s; values fade in from 1.5 s.
    // An empty period gets a small faint dot on the baseline.
    for (var i = 0; i < n; i++) {
      final dt = ((t - (0.3 + 0.2 * i)) / 0.5).clamp(0.0, 1.0);
      final p = pts[i];
      if (p == null) {
        if (dt > 0) {
          final x = (n == 1 ? 150 : padX + i * stepX) * sx;
          canvas.drawCircle(Offset(x, baseY), 2,
              Paint()..color = OmegaPalette.slate.withValues(alpha: 0.25 * dt));
        }
        continue;
      }
      if (dt > 0) {
        final r = dt < 0.6 ? 5 * (dt / 0.6) : 5 - 1.5 * ((dt - 0.6) / 0.4);
        canvas.drawCircle(p, r, Paint()..color = Colors.white);
        canvas.drawCircle(
            p,
            r,
            Paint()
              ..shader = lineShader
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.4);
      }
      final vt = ((t - 1.5) / 0.4).clamp(0.0, 1.0);
      if (vt > 0) {
        final tp = TextPainter(
          text: TextSpan(
              text: '${values[i]}%',
              style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: OmegaPalette.primary.withValues(alpha: vt),
                  fontFeatures: const [FontFeature.tabularFigures()])),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas,
            Offset(p.dx - tp.width / 2, p.dy - 8 * sy - tp.height + 2));
      }
    }
  }

  @override
  bool shouldRepaint(_ChartPainter o) => !listEquals(o.values, values) || o.t != t;
}
