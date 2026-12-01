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
                data: (rows) =>
                    _body(context, l, computeProgress(rows, weeks: _weeks)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l, ProgressData d) {
    final t = context.tokens;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        FadeUp(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.pgPageTitle,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(l.pgPageSub,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: OmegaPalette.slate)),
          ]),
        ),
        const SizedBox(height: 14),
        // Period tabs
        FadeUp(
          delayMs: 80,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: OmegaPalette.card,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: OmegaPalette.border),
            ),
            child: Row(children: [
              _tab(l.pgTab4w, 4),
              _tab(l.pgTab8w, 8),
              _tab(l.pgTabAll, 0),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        FadeUp(
          delayMs: 140,
          child: Row(children: [
            _stat(context, Icons.bolt_rounded, OmegaPalette.warning,
                l.pgStatSessionsLabel, '${d.totalSessions}'),
            const SizedBox(width: 10),
            _stat(context, Icons.schedule_rounded, OmegaPalette.blue,
                l.pgStatTimeLabel, '${d.totalMinutes}'),
          ]),
        ),
        const SizedBox(height: 10),
        FadeUp(
          delayMs: 180,
          child: Row(children: [
            _stat(
                context,
                Icons.trending_up_rounded,
                d.avgImprove >= 0
                    ? OmegaPalette.success
                    : OmegaPalette.error,
                l.pgStatImproveLabel,
                '${d.avgImprove >= 0 ? '+' : ''}${d.avgImprove}'),
            const SizedBox(width: 10),
            _stat(context, Icons.local_fire_department_rounded,
                OmegaPalette.error, l.pgStatStreakLabel, '${d.streak}'),
          ]),
        ),
        if (d.weeklyAccuracy.isNotEmpty) ...[
          const SizedBox(height: 18),
          FlowSectionHead(l.pgChartSectionTitle, delayMs: 220),
          const SizedBox(height: 10),
          FadeUp(
            delayMs: 240,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: OmegaPalette.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: OmegaPalette.border),
              ),
              child: Column(children: [
                SizedBox(
                  height: 140,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _ChartPainter(d.weeklyAccuracy),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < d.weeklyAccuracy.length; i++)
                      Text('${l.pgWeekLabel} ${i + 1}',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: OmegaPalette.slate)),
                  ],
                ),
              ]),
            ),
          ),
        ],
        if (d.skills.isNotEmpty) ...[
          const SizedBox(height: 18),
          FlowSectionHead(l.pgInsightsSectionTitle, delayMs: 280),
          const SizedBox(height: 10),
          FadeUp(delayMs: 300, child: _insights(context, l, d)),
          const SizedBox(height: 18),
          FlowSectionHead(l.pgSkillsSectionTitle, delayMs: 340),
          const SizedBox(height: 10),
          FadeUp(
            delayMs: 360,
            child: Column(children: [
              for (final s in d.skills) _skillRow(context, l, s),
            ]),
          ),
        ],
        const SizedBox(height: 18),
        FlowSectionHead(l.pgHistorySectionTitle, delayMs: 400),
        const SizedBox(height: 10),
        FadeUp(
          delayMs: 420,
          child: Container(
            decoration: BoxDecoration(
              color: OmegaPalette.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: OmegaPalette.border),
            ),
            child: d.history.isEmpty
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
                    for (var i = 0; i < d.history.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: OmegaPalette.border),
                      _historyRow(context, l, d.history[i]),
                    ],
                  ]),
          ),
        ),
        const SizedBox(height: 16),
        FadeUp(
          delayMs: 460,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: t.brandGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(children: [
              const Icon(Icons.psychology_alt_rounded,
                  color: Colors.white, size: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.pgReassessTitle,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800)),
                      Text(l.pgReassessSub,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  color:
                                      Colors.white.withValues(alpha: 0.9))),
                    ]),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: OmegaPalette.primary),
                onPressed: () => context.push(Routes.assessmentIntro),
                child: Text(l.pgReassessBtn),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _tab(String label, int weeks) {
    final active = _weeks == weeks;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _weeks = weeks),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? OmegaPalette.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: active ? Colors.white : OmegaPalette.slate,
                  fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  Widget _stat(BuildContext context, IconData icon, Color color, String label,
      String value) {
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

  Widget _insights(BuildContext context, AppLocalizations l, ProgressData d) {
    final sorted = [...d.skills]..sort((a, b) => b.current.compareTo(a.current));
    final best = sorted.first;
    final worst = sorted.last;
    final byImprove = [...d.skills]..sort((a, b) => b.diff.compareTo(a.diff));
    final improved = byImprove.first;
    final items = [
      (Icons.star_rounded, OmegaPalette.warning, '${d.streak}', l.pgInsStreak, ''),
      (Icons.check_circle_outline_rounded, OmegaPalette.success,
          '${best.current}%', l.pgInsBest, skillName(l, best.key)),
      (Icons.error_outline_rounded, OmegaPalette.error, '${worst.current}%',
          l.pgInsWeak, skillName(l, worst.key)),
      (Icons.trending_up_rounded, OmegaPalette.blue,
          '${improved.diff >= 0 ? '+' : ''}${improved.diff}%',
          l.pgInsImproved, skillName(l, improved.key)),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.5,
      children: [
        for (final i in items)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: OmegaPalette.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: OmegaPalette.border),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(i.$1, size: 18, color: i.$2),
              const Spacer(),
              Text(i.$3,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900)),
              Text(i.$4,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: OmegaPalette.slate)),
              if (i.$5.isNotEmpty)
                Text(i.$5,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: i.$2, fontWeight: FontWeight.w700)),
            ]),
          ),
      ],
    );
  }

  Widget _skillRow(BuildContext context, AppLocalizations l, SkillProgress s) {
    final color = s.diff > 3
        ? OmegaPalette.success
        : s.diff < -3
            ? OmegaPalette.error
            : OmegaPalette.slate;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: OmegaPalette.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: OmegaPalette.border),
      ),
      child: Column(children: [
        Row(children: [
          Icon(skillIcon(s.key), size: 20, color: OmegaPalette.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(skillName(l, s.key),
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ),
          Icon(
              s.diff > 3
                  ? Icons.trending_up_rounded
                  : s.diff < -3
                      ? Icons.trending_down_rounded
                      : Icons.trending_flat_rounded,
              size: 16,
              color: color),
          const SizedBox(width: 4),
          Text('${s.diff > 0 ? '+' : ''}${s.diff}%',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: color, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 10),
        _bar(context, l.pgFirstLabel, s.first, OmegaPalette.slate),
        const SizedBox(height: 6),
        _bar(context, l.pgCurrentLabel, s.current, OmegaPalette.primary),
      ]),
    );
  }

  Widget _bar(BuildContext context, String label, int value, Color color) {
    return Row(children: [
      SizedBox(
          width: 56,
          child: Text(label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: OmegaPalette.slate))),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: value.clamp(0, 100) / 100,
            minHeight: 7,
            color: color,
            backgroundColor: OmegaPalette.border,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text('$value%',
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(fontWeight: FontWeight.w800)),
    ]);
  }

  Widget _historyRow(BuildContext context, AppLocalizations l, HistoryItem h) {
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(children: [
        Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
                shape: BoxShape.circle, color: OmegaPalette.primary)),
        const SizedBox(width: 10),
        SizedBox(
            width: 88,
            child: Text(label,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700))),
        Expanded(
          child: Text(
              '${h.exercises} ${l.pgExercises} · ${h.minutes} ${l.pgStatTimeUnit}',
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: OmegaPalette.slate)),
        ),
        Text('${h.accuracy}%',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: color, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

/// Line+area chart of weekly average accuracy, port of the prototype's SVG.
class _ChartPainter extends CustomPainter {
  _ChartPainter(this.values);
  final List<int> values;

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 20.0, padY = 16.0;
    final w = size.width - padX * 2;
    final h = size.height - padY * 2;

    final gridPaint = Paint()
      ..color = OmegaPalette.primary.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = padY + (i / 4) * h;
      canvas.drawLine(Offset(padX, y), Offset(padX + w, y), gridPaint);
    }
    if (values.isEmpty) return;

    final pts = <Offset>[
      for (var i = 0; i < values.length; i++)
        Offset(
          padX + (values.length == 1 ? w / 2 : i * w / (values.length - 1)),
          padY + (1 - values[i].clamp(0, 100) / 100) * h,
        ),
    ];

    final area = Path()
      ..moveTo(pts.first.dx, padY + h)
      ..addPolygon(pts, false)
      ..lineTo(pts.last.dx, padY + h)
      ..close();
    canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              OmegaPalette.primary.withValues(alpha: 0.25),
              OmegaPalette.primary.withValues(alpha: 0.02),
            ],
          ).createShader(Rect.fromLTWH(0, padY, size.width, h)));

    final line = Path()..addPolygon(pts, false);
    canvas.drawPath(
        line,
        Paint()
          ..color = OmegaPalette.primary
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round);

    final dotPaint = Paint()..color = OmegaPalette.primary;
    for (var i = 0; i < pts.length; i++) {
      canvas.drawCircle(pts[i], 3.5, dotPaint);
      final tp = TextPainter(
        text: TextSpan(
            text: '${values[i]}%',
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: OmegaPalette.slate)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pts[i].dx - tp.width / 2, pts[i].dy - 16));
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) => old.values != values;
}
