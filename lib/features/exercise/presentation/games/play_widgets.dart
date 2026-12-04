import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/omega_tokens.dart';

/// wrongShake: 0, -6, 0, 6, 0 over 0.4 s. Used by wrong picks.
class ShakeOnce extends StatelessWidget {
  const ShakeOnce({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 400),
        builder: (_, v, c) => Transform.translate(
            offset: Offset(
                v < 0.25
                    ? -6 * (v / 0.25)
                    : v < 0.75
                        ? -6 + 12 * ((v - 0.25) / 0.5)
                        : 6 * (1 - (v - 0.75) / 0.25),
                0),
            child: c),
        child: child,
      );
}

/// A white option tile of the turn-based games (.opt-btn): idle is white
/// with a 1.5px border; correct is green, wrong is red and shakes, revealed
/// is the green reveal of the right answer; the rest dim once locked.
enum PlayOpt { idle, correct, wrong, revealed }

class PlayOptionButton extends StatelessWidget {
  const PlayOptionButton({
    super.key,
    required this.label,
    required this.state,
    required this.onTap,
    this.locked = false,
    this.fontSize = 20,
    this.vPad = 18,
  });
  final String label;
  final PlayOpt state;
  final VoidCallback onTap;
  final bool locked;
  final double fontSize, vPad;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    const green = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF22C55E), Color(0xFF4ADE80)]);
    const red = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEF4444), Color(0xFFF87171)]);
    final gradient = switch (state) {
      PlayOpt.correct || PlayOpt.revealed => green,
      PlayOpt.wrong => red,
      PlayOpt.idle => null,
    };
    final glow = switch (state) {
      PlayOpt.correct => OmegaPalette.success,
      PlayOpt.wrong => OmegaPalette.error,
      _ => null,
    };
    Widget w = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: const Cubic(0.65, 0, 0.35, 1),
      transform:
          Matrix4.translationValues(0, state == PlayOpt.correct ? -2 : 0, 0),
      padding: EdgeInsets.symmetric(vertical: vPad, horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: gradient == null ? OmegaPalette.card : null,
        gradient: gradient,
        borderRadius: t.rLg,
        border: gradient == null
            ? Border.all(color: OmegaPalette.border, width: 1.5)
            : null,
        boxShadow: glow == null
            ? null
            : [
                BoxShadow(
                    color: glow.withValues(alpha: 0.32),
                    blurRadius: 28,
                    offset: const Offset(0, 12)),
              ],
      ),
      child: Text(label,
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              letterSpacing: ar ? 0 : -0.3,
              color: gradient == null ? OmegaPalette.navy : Colors.white,
              fontFeatures: const [FontFeature.tabularFigures()])),
    );
    if (state == PlayOpt.wrong) w = ShakeOnce(child: w);
    // disabled (locked, not the picked or revealed one) tiles dim to 50%
    if (locked && state == PlayOpt.idle) w = Opacity(opacity: 0.5, child: w);
    return GestureDetector(
        behavior: HitTestBehavior.opaque, onTap: locked ? null : onTap, child: w);
  }
}

/// .mem-timer-wrap: 54px ring, teal gradient stroke on a faint track; the
/// number and ring turn red and the number blinks at 3 s or less.
class PlayTimerRing extends StatefulWidget {
  const PlayTimerRing(
      {super.key,
      required this.secondsLeft,
      required this.total,
      this.endColor = const Color(0xFF2EC4B6)});
  final int secondsLeft, total;

  /// Second stop of the ring gradient: teal for memory, pink for reasoning.
  final Color endColor;
  @override
  State<PlayTimerRing> createState() => _PlayTimerRingState();
}

class _PlayTimerRingState extends State<PlayTimerRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 600));

  @override
  void didUpdateWidget(PlayTimerRing old) {
    super.didUpdateWidget(old);
    final warn = widget.secondsLeft <= 3;
    if (warn && !_blink.isAnimating) _blink.repeat(reverse: true);
    if (!warn && _blink.isAnimating) _blink.stop();
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final warn = widget.secondsLeft <= 3;
    final frac =
        widget.total <= 0 ? 0.0 : (widget.secondsLeft / widget.total).clamp(0.0, 1.0);
    return SizedBox(
      width: 54,
      height: 54,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: frac, end: frac),
              duration: const Duration(milliseconds: 900),
              builder: (_, v, __) =>
                  CustomPaint(painter: _RingPainter(v, warn, widget.endColor)),
            ),
          ),
          AnimatedBuilder(
            animation: _blink,
            builder: (_, __) => Opacity(
              opacity: warn ? 1 - 0.6 * _blink.value : 1,
              child: Text('${widget.secondsLeft}',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      color:
                          warn ? OmegaPalette.error : OmegaPalette.primary)),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.frac, this.warn, this.end);
  final double frac;
  final bool warn;
  final Color end;
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width * 23 / 50;
    final c = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 * size.width / 50
          ..color = OmegaPalette.primary.withValues(alpha: 0.10));
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5 * size.width / 50
      ..strokeCap = StrokeCap.round;
    if (warn) {
      ring.color = const Color(0xFFEF4444);
    } else {
      ring.shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [const Color(0xFF0E9487), end])
          .createShader(Offset.zero & size);
    }
    canvas.drawArc(rect, -pi / 2, 2 * pi * frac, false, ring);
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.frac != frac || o.warn != warn || o.end != end;
}
