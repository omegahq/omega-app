import 'package:material_ui/material_ui.dart';

/// The five skill illustrations of exercise-instructions.html (ILLUSTRATIONS),
/// drawn on a 200x200 canvas and scaled to fit. The prototype floats the
/// shapes with CSS keyframes; here they are drawn still, the glow behind
/// them pulses.
class ExerciseIllustration extends StatefulWidget {
  const ExerciseIllustration(this.skill, {super.key, this.size = 130});
  final String skill;
  final double size;
  @override
  State<ExerciseIllustration> createState() => _State();
}

class _State extends State<ExerciseIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2800))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // pulseGlow: opacity .6 -> 1, scale 1 -> 1.08
          AnimatedBuilder(
            animation: _c,
            builder: (_, __) => Opacity(
              opacity: 0.6 + 0.4 * _c.value,
              child: Transform.scale(
                scale: 1 + 0.08 * _c.value,
                child: Container(
                  width: widget.size + 16,
                  height: widget.size + 16,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                        colors: [Color(0x2E0E9487), Color(0x000E9487)],
                        stops: [0, 0.65]),
                  ),
                ),
              ),
            ),
          ),
          CustomPaint(
            key: Key('illus_${widget.skill}'),
            size: Size(widget.size, widget.size),
            painter: _Painter(widget.skill),
          ),
        ],
      ),
    );
  }
}

class _Painter extends CustomPainter {
  _Painter(this.skill);
  final String skill;

  static const _teal = Color(0xFF0E9487), _teal2 = Color(0xFF2EC4B6);
  static const _blue = Color(0xFF3B82F6), _purple = Color(0xFF8B5CF6);
  static const _amber = Color(0xFFFBBF24), _amber2 = Color(0xFFF59E0B);
  static const _red = Color(0xFFEF4444), _red2 = Color(0xFFF87171);
  static const _pink = Color(0xFFEC4899);

  Shader _g(Rect r, List<Color> c) => LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight, colors: c)
      .createShader(r);

  void _ring(Canvas cv, double r, Color c, double op, [double w = 0.8]) =>
      cv.drawCircle(
          const Offset(100, 100),
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w
            ..color = c.withValues(alpha: op));

  void _num(Canvas cv, String s, Offset at, double fs) {
    final tp = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(
              color: Colors.white, fontSize: fs, fontWeight: FontWeight.w800)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(cv, at - Offset(tp.width / 2, tp.height / 2));
  }

  void _tile(Canvas cv, Rect r, double rad, List<Color> c, String n, double fs) {
    cv.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(rad)),
        Paint()..shader = _g(r, c));
    _num(cv, n, r.center, fs);
  }

  @override
  void paint(Canvas cv, Size size) {
    cv.save();
    cv.scale(size.width / 200, size.height / 200);
    switch (skill) {
      case 'attention':
        _ring(cv, 78, _teal, 0.15);
        final r = Rect.fromCircle(center: const Offset(100, 100), radius: 42);
        for (final (rad, op) in [(42.0, 0.3), (28.0, 0.5)]) {
          cv.drawCircle(
              const Offset(100, 100),
              rad,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3
                ..shader = _g(r, [_red.withValues(alpha: op), _red2.withValues(alpha: op)]));
        }
        cv.drawCircle(const Offset(100, 100), 14,
            Paint()..shader = _g(Rect.fromCircle(center: const Offset(100, 100), radius: 14), [_red, _red2]));
        cv.drawCircle(const Offset(100, 100), 5, Paint()..color = Colors.white);
        const sq = Rect.fromLTWH(42, 62, 16, 16);
        cv.drawRRect(RRect.fromRectAndRadius(sq, const Radius.circular(3)),
            Paint()..shader = _g(sq, [_blue.withValues(alpha: 0.85), _purple.withValues(alpha: 0.85)]));
        cv.drawCircle(const Offset(150, 130), 9,
            Paint()..color = _teal2.withValues(alpha: 0.8));
      case 'problem':
        _ring(cv, 78, _teal, 0.15);
        final a = Path()
          ..moveTo(60, 60)..lineTo(96, 60)..lineTo(96, 78)
          ..cubicTo(90, 78, 88, 82, 88, 86)..cubicTo(88, 90, 90, 94, 96, 94)
          ..lineTo(96, 112)..lineTo(60, 112)..close();
        final b = Path()
          ..moveTo(104, 60)..lineTo(140, 60)..lineTo(140, 78)
          ..cubicTo(134, 78, 132, 82, 132, 86)..cubicTo(132, 90, 134, 94, 140, 94)
          ..lineTo(140, 112)..lineTo(104, 112)..lineTo(104, 94)
          ..cubicTo(110, 94, 112, 90, 112, 86)..cubicTo(112, 82, 110, 78, 104, 78)..close();
        final c = Path()
          ..moveTo(60, 120)..lineTo(78, 120)
          ..cubicTo(78, 114, 82, 112, 86, 112)..cubicTo(90, 112, 94, 114, 94, 120)
          ..lineTo(112, 120)..lineTo(112, 156)..lineTo(94, 156)
          ..cubicTo(94, 150, 90, 148, 86, 148)..cubicTo(82, 148, 78, 150, 78, 156)
          ..lineTo(60, 156)..close();
        cv.drawPath(a, Paint()..shader = _g(a.getBounds(), [_teal, _teal2]));
        cv.drawPath(b, Paint()..shader = _g(b.getBounds(), [_blue, _purple]));
        cv.drawPath(c, Paint()..shader = _g(c.getBounds(), [_purple, _pink]));
      case 'visual':
        _ring(cv, 78, _teal, 0.15);
        final eye = Path()
          ..moveTo(40, 100)..quadraticBezierTo(100, 50, 160, 100)
          ..quadraticBezierTo(100, 150, 40, 100)..close();
        final eg = [_teal, _teal2, _blue];
        cv.drawPath(
            eye,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3
              ..strokeJoin = StrokeJoin.round
              ..shader = _g(eye.getBounds(), eg));
        cv.drawCircle(
            const Offset(100, 100),
            22,
            Paint()
              ..shader = _g(Rect.fromCircle(center: const Offset(100, 100), radius: 22), eg));
        cv.drawCircle(const Offset(100, 100), 10, Paint()..color = Colors.white);
        cv.drawCircle(const Offset(95, 95), 3, Paint()..color = Colors.white);
      case 'reasoning':
        _ring(cv, 78, _blue, 0.15);
        _ring(cv, 60, _blue, 0.25);
        const nodes = [Offset(60, 60), Offset(140, 60), Offset(60, 140), Offset(140, 140)];
        for (var i = 0; i < nodes.length; i++) {
          cv.drawLine(
              nodes[i],
              const Offset(100, 100),
              Paint()
                ..strokeWidth = 1.8
                ..color = (i.isEven ? _blue : _pink).withValues(alpha: 0.5));
        }
        void dot(Offset o, double r, List<Color> c) => cv.drawCircle(o, r,
            Paint()..shader = _g(Rect.fromCircle(center: o, radius: r), c));
        dot(nodes[0], 12, [_blue, _pink]);
        dot(nodes[1], 12, [_teal, _blue]);
        dot(const Offset(100, 100), 16, [_purple, _pink]);
        dot(nodes[2], 12, [_teal, _blue]);
        dot(nodes[3], 12, [_blue, _pink]);
        cv.drawCircle(const Offset(100, 100), 6, Paint()..color = Colors.white);
      default: // memory
        _ring(cv, 78, _teal, 0.15);
        _ring(cv, 60, _teal, 0.25);
        _tile(cv, const Rect.fromLTWH(55, 75, 32, 32), 8, [_teal, _teal2], '1', 18);
        _tile(cv, const Rect.fromLTWH(84, 84, 36, 36), 9, [_blue, _purple], '2', 20);
        _tile(cv, const Rect.fromLTWH(117, 90, 32, 32), 8, [_amber, _amber2], '3', 18);
    }
    cv.restore();
  }

  @override
  bool shouldRepaint(_Painter old) => old.skill != skill;
}
