import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/audio/sound.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../exercise_play_screen.dart';

int _rnd(Random r, int min, int max) => min + r.nextInt(max - min + 1);

const _palette = [
  Color(0xFF0E9487),
  Color(0xFF3B82F6),
  Color(0xFF8B5CF6),
  Color(0xFFF59E0B),
  Color(0xFFEC4899),
  Color(0xFF22C55E),
];

class _VisualShape {
  const _VisualShape(this.kind, this.colorIdx,
      {this.roofColorIdx = 0, this.rotated = 0, this.mirrored = false});
  final String kind; // heart | house | star5 | star6
  final int colorIdx, roofColorIdx;
  final int rotated;
  final bool mirrored;
}

/// Port of the VISUAL game: pick the option identical to the target
/// (distractors are mirrored, recolored, rotated, or a different shape).
class VisualGame extends ConsumerStatefulWidget {
  const VisualGame({super.key, required this.state, required this.onRound});
  final PlayState state;
  final void Function(bool success) onRound;

  @override
  ConsumerState<VisualGame> createState() => _VisualGameState();
}

class _VisualGameState extends ConsumerState<VisualGame> {
  final _rng = Random();
  late _VisualShape target;
  late List<_VisualShape> options;
  late int correctIdx;
  int? picked;

  PlayState get s => widget.state;

  @override
  void initState() {
    super.initState();
    _gen();
  }

  void _gen() {
    final color = _rnd(_rng, 0, _palette.length - 1);
    final roof = _rnd(_rng, 0, _palette.length - 1);
    final other = (color + 2) % _palette.length;
    final v = _rnd(_rng, 0, 2);
    _VisualShape correct;
    List<_VisualShape> wrongs;
    if (v == 0) {
      target = _VisualShape('heart', color);
      correct = target;
      wrongs = [
        _VisualShape('heart', color, mirrored: true),
        _VisualShape('heart', other),
        _VisualShape('heart', color, rotated: 180),
      ];
    } else if (v == 1) {
      target = _VisualShape('house', color, roofColorIdx: roof);
      correct = target;
      wrongs = [
        _VisualShape('house', color, roofColorIdx: roof, mirrored: true),
        _VisualShape('house', color, roofColorIdx: roof, rotated: 180),
        _VisualShape('house', other, roofColorIdx: roof),
      ];
    } else {
      target = const _VisualShape('star5', 0).copyColor(color);
      correct = target;
      wrongs = [
        const _VisualShape('star6', 0).copyColor(color),
        const _VisualShape('star5', 0).copyColor(other),
        const _VisualShape('star6', 0).copyColor(color),
      ];
    }
    options = [correct, ...wrongs]..shuffle(_rng);
    correctIdx = options.indexOf(correct);
  }

  void _pick(int i) {
    if (s.locked) return;
    s.locked = true;
    setState(() => picked = i);
    ref
        .read(soundServiceProvider)
        .play(i == correctIdx ? SoundId.correct : SoundId.wrong);
    widget.onRound(i == correctIdx);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Center(
          child: Container(
            width: 120,
            height: 120,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: OmegaPalette.card,
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: OmegaPalette.primary, width: 2),
            ),
            child: CustomPaint(painter: _VisualPainter(target)),
          ),
        ),
        const SizedBox(height: 22),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.4,
          children: [
            for (var i = 0; i < options.length; i++)
              _VisualOpt(
                shape: options[i],
                state: picked == null
                    ? _VOpt.idle
                    : i == correctIdx
                        ? _VOpt.correct
                        : picked == i
                            ? _VOpt.wrong
                            : _VOpt.idle,
                onTap: () => _pick(i),
              ),
          ],
        ),
      ],
    );
  }
}

extension on _VisualShape {
  _VisualShape copyColor(int c) =>
      _VisualShape(kind, c, roofColorIdx: roofColorIdx);
}

enum _VOpt { idle, correct, wrong }

class _VisualOpt extends StatelessWidget {
  const _VisualOpt(
      {required this.shape, required this.state, required this.onTap});
  final _VisualShape shape;
  final _VOpt state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border = switch (state) {
      _VOpt.correct => OmegaPalette.success,
      _VOpt.wrong => OmegaPalette.error,
      _VOpt.idle => OmegaPalette.border,
    };
    return Material(
      color: OmegaPalette.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 2),
          ),
          child: CustomPaint(painter: _VisualPainter(shape)),
        ),
      ),
    );
  }
}

/// Draws the prototype's SVG shapes (heart, house, star) in a 100x100
/// viewBox, with rotate/mirror transforms like the original.
class _VisualPainter extends CustomPainter {
  _VisualPainter(this.shape);
  final _VisualShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    canvas.save();
    canvas.scale(scale);
    if (shape.rotated != 0) {
      canvas.translate(50, 50);
      canvas.rotate(shape.rotated * pi / 180);
      canvas.translate(-50, -50);
    }
    if (shape.mirrored) {
      canvas.translate(50, 0);
      canvas.scale(-1, 1);
      canvas.translate(-50, 0);
    }
    final paint = Paint()..color = _palette[shape.colorIdx];
    switch (shape.kind) {
      case 'heart':
        final p = Path()
          ..moveTo(50, 82)
          ..cubicTo(20, 60, 15, 40, 30, 28)
          ..cubicTo(40, 20, 50, 28, 50, 38)
          ..cubicTo(50, 28, 60, 20, 70, 28)
          ..cubicTo(85, 40, 80, 60, 50, 82)
          ..close();
        canvas.drawPath(p, paint);
      case 'house':
        canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(28, 48, 44, 38),
                const Radius.circular(3)),
            paint);
        final roof = Path()
          ..moveTo(22, 48)
          ..lineTo(50, 20)
          ..lineTo(78, 48)
          ..close();
        canvas.drawPath(roof, Paint()..color = _palette[shape.roofColorIdx]);
        canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(44, 62, 12, 24),
                const Radius.circular(2)),
            Paint()..color = const Color(0xFFF8FAFC));
      case 'star5':
        canvas.drawPath(
            _poly([
              [50, 15], [60, 42], [88, 42], [66, 58], [74, 86],
              [50, 70], [26, 86], [34, 58], [12, 42], [40, 42],
            ]),
            paint);
      case 'star6':
        canvas.drawPath(
            _poly([
              [50, 12], [65, 28], [82, 25], [80, 42], [88, 58], [75, 68],
              [65, 85], [50, 78], [35, 85], [25, 68], [12, 58], [20, 42],
              [18, 25], [35, 28],
            ]),
            paint);
    }
    canvas.restore();
  }

  Path _poly(List<List<double>> pts) {
    final p = Path()..moveTo(pts[0][0], pts[0][1]);
    for (var i = 1; i < pts.length; i++) {
      p.lineTo(pts[i][0], pts[i][1]);
    }
    return p..close();
  }

  @override
  bool shouldRepaint(_VisualPainter old) => old.shape != shape;
}
