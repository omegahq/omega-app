import 'dart:math';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../data/ai_analysis_repository.dart';
import 'assessment_complete_screen.dart' show BounceDots;
import 'widgets/flow_bits.dart';

/// ai-analysis.html. The prototype's 10s / 5-step animation is kept; the real
/// analysis (AiAnalysisRepository) runs at the same time and the screen leaves
/// when both are finished. A slow service therefore holds the bar at 100%.
class AiAnalysisScreen extends ConsumerStatefulWidget {
  const AiAnalysisScreen({super.key});
  @override
  ConsumerState<AiAnalysisScreen> createState() => _State();
}

class _State extends ConsumerState<AiAnalysisScreen>
    with SingleTickerProviderStateMixin {
  static const total = Duration(seconds: 10);
  late final AnimationController _c =
      AnimationController(vsync: this, duration: total);
  Timer? _leaveTimer;
  bool _analysisDone = false, _animDone = false, _left = false;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        _animDone = true;
        _maybeLeave();
      }
    });
    _c.forward();
    // Errors are handled inside the repository (falls back to a local report).
    Future.microtask(() => ref
        .read(analysisProvider.notifier)
        .refresh()
        .whenComplete(() {
      _analysisDone = true;
      _maybeLeave();
    }));
  }

  void _maybeLeave() {
    if (_left || !_analysisDone || !_animDone || !mounted) return;
    _left = true;
    _leaveTimer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) context.go(Routes.cognitiveProfile);
    });
  }

  @override
  void dispose() {
    _leaveTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final steps = [
      l.anaStep0, l.anaStep1, l.anaStep2, l.anaStep3, l.anaStep4,
    ];
    return FlowScaffold(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 20, 28, 40),
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) {
              final p = _c.value;
              final step = (p * 5).floor().clamp(0, 4);
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _Brain(),
                  const SizedBox(height: 22),
                  FadeUp(
                    delayMs: 500,
                    durationMs: 700,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Column(children: [
                        Text(l.anaTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: OmegaPalette.navy,
                                letterSpacing: -0.4,
                                height: 1.25)),
                        const SizedBox(height: 10),
                        Text(l.anaSubtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 13.5,
                                color: OmegaPalette.slate,
                                height: 1.6)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 22),
                  FadeUp(
                    delayMs: 650,
                    durationMs: 700,
                    child: _MessageBox(
                        label: steps[step]),
                  ),
                  const SizedBox(height: 22),
                  FadeUp(
                    delayMs: 800,
                    durationMs: 700,
                    child: _Progress(label: l.anaProgress, value: p),
                  ),
                  const SizedBox(height: 22),
                  FadeUp(
                    delayMs: 950,
                    durationMs: 700,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Column(
                        children: [
                          for (var i = 0; i < steps.length; i++) ...[
                            if (i > 0) const SizedBox(height: 8),
                            _StepItem(
                                text: steps[i],
                                done: i < step,
                                active: i == step),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320, minHeight: 44),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: context.tokens.rMd,
            border: Border.all(color: OmegaPalette.border, width: 1.5),
            boxShadow: [
              BoxShadow(
                  color: OmegaPalette.navy.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 6)),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.4), end: Offset.zero)
                    .animate(a),
                child: c,
              ),
            ),
            child: Row(
              key: ValueKey(label),
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: OmegaPalette.navy)),
                ),
                const SizedBox(width: 8),
                const BounceDots(color: OmegaPalette.primary),
              ],
            ),
          ),
        ),
      );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.label, required this.value});
  final String label;
  final double value;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(Localizations.localeOf(context).languageCode == 'ar'
                    ? label
                    : label.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: OmegaPalette.slate,
                        letterSpacing: 0.3)),
                Text('${(value * 100).round()}%',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: OmegaPalette.primary)),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: OmegaPalette.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FractionallySizedBox(
                  widthFactor: value.clamp(0.0, 1.0),
                heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: context.tokens.brandGradient,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                            color:
                                OmegaPalette.primary.withValues(alpha: 0.5),
                            blurRadius: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

class _StepItem extends StatelessWidget {
  const _StepItem({required this.text, required this.done, required this.active});
  final String text;
  final bool done, active;
  @override
  Widget build(BuildContext context) {
    final border = done
        ? OmegaPalette.success.withValues(alpha: 0.3)
        : active
            ? OmegaPalette.primary.withValues(alpha: 0.3)
            : OmegaPalette.border;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 400),
      opacity: active ? 1 : (done ? 0.85 : 0.5),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: done
              ? OmegaPalette.success.withValues(alpha: 0.04)
              : Colors.white,
          borderRadius: context.tokens.rSm,
          border: Border.all(color: border),
          boxShadow: active
              ? [
                  BoxShadow(
                      color: OmegaPalette.primary.withValues(alpha: 0.08),
                      blurRadius: 14,
                      offset: const Offset(0, 4)),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done
                    ? OmegaPalette.success
                    : active
                        ? OmegaPalette.primary.withValues(alpha: 0.1)
                        : null,
                border: Border.all(
                    color: done
                        ? OmegaPalette.success
                        : active
                            ? OmegaPalette.primary
                            : OmegaPalette.border,
                    width: 2),
              ),
              child: done
                  ? const Icon(Icons.check, size: 10, color: Colors.white)
                  : active
                      ? Center(
                          child: Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                  color: OmegaPalette.primary,
                                  shape: BoxShape.circle)))
                      : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: OmegaPalette.navy)),
            ),
          ],
        ),
      ),
    );
  }
}

/// The 200x200 brain from the prototype SVG (same path and node coordinates)
/// with the glow and the two dashed orbit rings.
class _Brain extends StatefulWidget {
  const _Brain();
  @override
  State<_Brain> createState() => _BrainState();
}

class _BrainState extends State<_Brain> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(seconds: 24))
    ..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutBack,
      builder: (_, v, c) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.7 + 0.3 * v, child: c),
      ),
      child: SizedBox(
        width: 200,
        height: 200,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(painter: _BrainPainter(_c.value)),
        ),
      ),
    );
  }
}

class _BrainPainter extends CustomPainter {
  _BrainPainter(this.t); // 0..1 over 24s
  final double t;

  static const _nodes = [
    Offset(70, 65), Offset(100, 52), Offset(132, 60),
    Offset(60, 85), Offset(140, 82), Offset(100, 90),
  ];
  static const _lines = [
    (0, 1, 0.35), (1, 2, 0.35), (0, 3, 0.35), (2, 4, 0.35),
    (3, 5, 0.35), (5, 4, 0.35), (5, 1, 0.25),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 200;
    canvas.scale(s);
    const c = Offset(100, 100);
    // glow
    final glow = 0.8 + 0.2 * sin(t * 24 / 2.6 * 2 * pi);
    canvas.drawCircle(
        c,
        120,
        Paint()
          ..shader = RadialGradient(colors: [
            OmegaPalette.primary.withValues(alpha: 0.25 * glow),
            const Color(0x000E9487),
          ], stops: const [0, 0.65])
              .createShader(Rect.fromCircle(center: c, radius: 120))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20));
    _dashedCircle(canvas, c, 95, OmegaPalette.purple.withValues(alpha: 0.35),
        1.5, t * 2 * pi * 2, 5);
    _dashedCircle(canvas, c, 75, OmegaPalette.primary.withValues(alpha: 0.3), 1,
        -t * 2 * pi * 3, 4);

    final brain = Path()
      ..moveTo(68, 88)
      ..cubicTo(58, 88, 52, 80, 54, 72)
      ..cubicTo(48, 68, 48, 58, 56, 54)
      ..cubicTo(56, 44, 66, 38, 76, 42)
      ..cubicTo(80, 34, 92, 32, 100, 38)
      ..cubicTo(108, 32, 120, 36, 124, 44)
      ..cubicTo(134, 42, 142, 50, 140, 60)
      ..cubicTo(146, 64, 146, 74, 138, 78)
      ..cubicTo(138, 84, 132, 90, 124, 88)
      ..cubicTo(120, 94, 110, 96, 104, 92)
      ..cubicTo(100, 98, 90, 100, 84, 96)
      ..cubicTo(78, 100, 70, 96, 68, 88)
      ..close();
    canvas.drawPath(
        brain,
        Paint()
          ..shader = const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                Color(0xFF0E9487), Color(0xFF2EC4B6), Color(0xFF3B82F6),
              ], stops: [0, 0.5, 1])
              .createShader(const Rect.fromLTWH(48, 32, 98, 68))
          ..color = Colors.white.withValues(alpha: 0.95));
    final fold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    void q(double x0, double y0, double cx, double cy, double x1, double y1,
        double a) {
      canvas.drawPath(
          Path()
            ..moveTo(x0, y0)
            ..quadraticBezierTo(cx, cy, x1, y1),
          fold..color = Colors.white.withValues(alpha: a));
    }

    q(72, 72, 82, 68, 90, 74, 0.5);
    q(92, 58, 102, 55, 110, 61, 0.5);
    q(114, 70, 122, 67, 128, 74, 0.5);
    q(82, 86, 96, 82, 110, 86, 0.4);
    final ln = Paint()
      ..strokeWidth = 0.6
      ..style = PaintingStyle.stroke;
    for (final (a, b, o) in _lines) {
      canvas.drawLine(_nodes[a], _nodes[b],
          ln..color = Colors.white.withValues(alpha: o));
    }
    for (var i = 0; i < _nodes.length; i++) {
      final ph = (t * 24 / 1.8 - i * 0.3 / 1.8) % 1.0;
      final k = 0.5 - 0.5 * cos(ph * 2 * pi);
      final sc = 1 + 0.4 * k;
      canvas.drawCircle(
          _nodes[i],
          3 * sc,
          Paint()
            ..shader = RadialGradient(colors: [
              OmegaPalette.purple.withValues(alpha: 0.4 + 0.6 * k),
              const Color(0x008B5CF6),
            ]).createShader(Rect.fromCircle(center: _nodes[i], radius: 3 * sc)));
      canvas.drawCircle(_nodes[i], 2 * sc,
          Paint()..color = Colors.white.withValues(alpha: 0.4 + 0.6 * k));
    }
  }

  void _dashedCircle(Canvas canvas, Offset c, double r, Color col, double w,
      double rot, double dash) {
    final p = Paint()
      ..color = col
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    final n = (2 * pi * r / (dash * 2)).floor();
    for (var i = 0; i < n; i++) {
      final a = rot + i * 2 * pi / n;
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), a,
          2 * pi / n / 2, false, p);
    }
  }

  @override
  bool shouldRepaint(_BrainPainter old) => old.t != t;
}
