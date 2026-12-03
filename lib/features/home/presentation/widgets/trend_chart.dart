import 'dart:ui' show PathMetric;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../../../progress/data/progress_provider.dart';
import '../../../progress/domain/progress_data.dart';
import 'home_cards.dart';
import '../../../demo/data/demo_mode.dart';
import '../../../demo/data/demo_data.dart';

/// Home "Weekly Trend" card (renderChart in home.html): a 4 week line with
/// area fill, white dots and a percent label per point. The prototype's
/// values are fixed sample numbers; these come from the person's exercise
/// sessions (average accuracy per calendar week). Weeks with no sessions are
/// left out of the line. With no sessions at all the card shows the stub text.
class WeeklyTrendCard extends ConsumerWidget {
  const WeeklyTrendCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final rows = ref.watch(progressSessionsProvider).value ?? const <SessionRow>[];
    final values = ref.watch(demoModeActiveProvider)
        ? <int?>[...demoWeeklyAccuracy]
        : trailingWeeklyAccuracy(rows);
    if (values.every((v) => v == null)) {
      return StripCard(
        child: Text(l.chartStub,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall),
      );
    }
    final dataWeeks = values.where((v) => v != null).length;
    return StripCard(
      child: Column(
        children: [
          SizedBox(
            height: dataWeeks < 2 ? 90 : 110,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1600),
              curve: const Cubic(0.65, 0, 0.35, 1),
              builder: (_, v, __) => CustomPaint(
                size: Size.infinite,
                painter: _TrendPainter(values, v),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                for (var i = 0; i < values.length; i++)
                  Expanded(
                    child: Text('${l.pgWeekLabel} ${i + 1}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: OmegaPalette.slate)),
                  ),
              ],
            ),
          ),
          if (dataWeeks < 2) ...[
            const SizedBox(height: 8),
            Text(l.chartNeedTwoWeeks,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter(this.values, this.progress);
  final List<int?> values;
  final double progress;

  static const _grad = [Color(0xFF0E9487), Color(0xFF3B82F6), Color(0xFF8B5CF6)];

  @override
  void paint(Canvas canvas, Size size) {
    const padY = 20.0;
    // Label columns line up with the week names below, so each point sits at
    // the centre of its column (same as the prototype's even spacing).
    final colW = size.width / values.length;
    final h = size.height - padY * 2;

    final grid = Paint()
      ..color = OmegaPalette.primary.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = padY + (i / 3) * h;
      for (double x = colW / 2; x < size.width - colW / 2; x += 7) {
        canvas.drawLine(Offset(x, y), Offset((x + 3).clamp(0, size.width - colW / 2), y), grid);
      }
    }

    final pts = <Offset>[];
    final vals = <int>[];
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      if (v == null) continue;
      pts.add(Offset(colW * (i + 0.5), padY + (1 - v.clamp(0, 100) / 100) * h));
      vals.add(v);
    }
    if (pts.isEmpty) return;

    final shader = const LinearGradient(colors: _grad)
        .createShader(Rect.fromLTWH(colW / 2, 0, size.width - colW, size.height));

    if (pts.length > 1) {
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
                OmegaPalette.primary.withValues(alpha: 0.22 * progress),
                OmegaPalette.primary.withValues(alpha: 0),
              ],
            ).createShader(Rect.fromLTWH(0, padY, size.width, h)));

      final full = Path()..addPolygon(pts, false);
      final drawn = Path();
      for (final PathMetric m in full.computeMetrics()) {
        drawn.addPath(m.extractPath(0, m.length * progress), Offset.zero);
      }
      canvas.drawPath(
          drawn,
          Paint()
            ..shader = shader
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.8
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round);
    }

    // Dots and labels pop in once the line has mostly been drawn.
    final pop = ((progress - 0.35) / 0.65).clamp(0.0, 1.0);
    if (pop == 0) return;
    for (var i = 0; i < pts.length; i++) {
      // A lone point is the whole chart, so it gets a bigger dot.
      final r = (pts.length == 1 ? 5.5 : 3.5) * pop;
      canvas.drawCircle(pts[i], r, Paint()..color = Colors.white);
      canvas.drawCircle(
          pts[i],
          r,
          Paint()
            ..shader = shader
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4);
      final tp = TextPainter(
        text: TextSpan(
            text: '${vals[i]}%',
            style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: OmegaPalette.primary.withValues(alpha: pop))),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pts[i].dx - tp.width / 2, pts[i].dy - 8 - tp.height / 2 - 4));
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.progress != progress || old.values != values;
}
