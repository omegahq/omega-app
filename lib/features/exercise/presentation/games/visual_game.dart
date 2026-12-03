import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/audio/sound.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../exercise_play_screen.dart';
import 'play_widgets.dart';

int _rnd(Random r, int min, int max) => min + r.nextInt(max - min + 1);

const _palette = [
  Color(0xFF0E9487),
  Color(0xFF3B82F6),
  Color(0xFF8B5CF6),
  Color(0xFFF59E0B),
  Color(0xFFEC4899),
  Color(0xFF22C55E),
];

class VisualShape {
  const VisualShape(this.kind, this.colorIdx,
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

/// One generated round: the target, four options (exactly one equal to the
/// target, all four pairwise different) and the index of the match.
/// A heart or a house is left-right symmetric, so a mirrored copy is the same
/// picture and is never used as a distractor.
@visibleForTesting
({VisualShape target, List<VisualShape> options, int correctIdx})
    buildVisualRound(Random rng) {
  final color = _rnd(rng, 0, _palette.length - 1);
  final roof = _rnd(rng, 0, _palette.length - 1);
  final other = (color + 2) % _palette.length;
  final otherRoof = (roof + 3) % _palette.length;
  final v = _rnd(rng, 0, 2);
  final VisualShape target;
  final List<VisualShape> wrongs;
  if (v == 0) {
    target = VisualShape('heart', color);
    wrongs = [
      VisualShape('heart', other),
      VisualShape('heart', color, rotated: 180),
      VisualShape('heart', color, rotated: 90),
    ];
  } else if (v == 1) {
    target = VisualShape('house', color, roofColorIdx: roof);
    wrongs = [
      VisualShape('house', color, roofColorIdx: otherRoof),
      VisualShape('house', color, roofColorIdx: roof, rotated: 180),
      VisualShape('house', other, roofColorIdx: roof),
    ];
  } else {
    target = VisualShape('star5', color);
    wrongs = [
      VisualShape('star6', color),
      VisualShape('star5', other),
      VisualShape('star6', other),
    ];
  }
  final options = [target, ...wrongs]..shuffle(rng);
  return (target: target, options: options, correctIdx: options.indexOf(target));
}

/// Two shapes draw the same picture when this matches.
extension VisualShapeLook on VisualShape {
  String get look =>
      '$kind/$colorIdx/${kind == 'house' ? roofColorIdx : 0}/$rotated/$mirrored';
}

class _VisualGameState extends ConsumerState<VisualGame> {
  final _rng = Random();
  late VisualShape target;
  late List<VisualShape> options;
  late int correctIdx;
  int? picked;

  PlayState get s => widget.state;

  @override
  void initState() {
    super.initState();
    _gen();
  }

  void _gen() {
    final r = buildVisualRound(_rng);
    target = r.target;
    options = r.options;
    correctIdx = r.correctIdx;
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
    final l = AppLocalizations.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final t = context.tokens;
    const blue = OmegaPalette.blue;
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
      children: [
        // .visual-instr
        Container(
          key: const Key('visualInstr'),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: blue.withValues(alpha: 0.08),
            borderRadius: t.rMd,
            border: Border.all(color: blue.withValues(alpha: 0.2)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.help_outline_rounded, size: 14, color: blue),
            const SizedBox(width: 6),
            Flexible(
              child: Text(l.plVisualInstr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: ar ? 13 : 12,
                      fontWeight: FontWeight.w600,
                      color: blue)),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Text(ar ? l.plVisualTarget : l.plVisualTarget.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: ar ? 11.5 : 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: ar ? 0 : 0.5,
                color: OmegaPalette.purple)),
        const SizedBox(height: 12),
        // .visual-target-card: 2:1, purple/blue tint
        AspectRatio(
          aspectRatio: 2,
          child: Container(
            key: const Key('visualTargetCard'),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: [
                    OmegaPalette.purple.withValues(alpha: 0.08),
                    blue.withValues(alpha: 0.08)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              borderRadius: t.rXl,
              border: Border.all(
                  color: OmegaPalette.purple.withValues(alpha: 0.25),
                  width: 1.5),
            ),
            child: Center(
              child: SizedBox(
                width: 160,
                height: 90,
                child: CustomPaint(painter: _VisualPainter(target)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (var r = 0; r < options.length; r += 2)
          Padding(
            padding: EdgeInsets.only(top: r == 0 ? 0 : 12),
            child: Row(children: [
              for (var i = r; i < r + 2 && i < options.length; i++) ...[
                if (i > r) const SizedBox(width: 12),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: _VisualOpt(
                      key: Key('visualOpt$i'),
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
                  ),
                ),
              ],
            ]),
          ),
      ],
    );
  }
}

enum _VOpt { idle, correct, wrong }

/// .visual-opt: square white tile. Correct lifts 3px with a green glow;
/// wrong is red, shakes once and fades to 70%.
class _VisualOpt extends StatelessWidget {
  const _VisualOpt(
      {super.key,
      required this.shape,
      required this.state,
      required this.onTap});
  final VisualShape shape;
  final _VOpt state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final correct = state == _VOpt.correct, wrong = state == _VOpt.wrong;
    Widget tile = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: const Cubic(0.65, 0, 0.35, 1),
      transform: Matrix4.translationValues(0, correct ? -3 : 0, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: correct || wrong ? null : Colors.white,
        gradient: correct
            ? LinearGradient(colors: [
                OmegaPalette.success.withValues(alpha: 0.10),
                OmegaPalette.success.withValues(alpha: 0.05)
              ], begin: Alignment.topLeft, end: Alignment.bottomRight)
            : wrong
                ? LinearGradient(colors: [
                    OmegaPalette.error.withValues(alpha: 0.10),
                    OmegaPalette.error.withValues(alpha: 0.05)
                  ], begin: Alignment.topLeft, end: Alignment.bottomRight)
                : null,
        borderRadius: t.rLg,
        border: Border.all(
            color: correct
                ? OmegaPalette.success
                : wrong
                    ? OmegaPalette.error
                    : OmegaPalette.border,
            width: correct || wrong ? 2.5 : 1.5),
        boxShadow: correct
            ? [
                BoxShadow(
                    color: OmegaPalette.success.withValues(alpha: 0.25),
                    blurRadius: 30,
                    offset: const Offset(0, 12))
              ]
            : null,
      ),
      child: FractionallySizedBox(
        widthFactor: 0.7,
        heightFactor: 0.7,
        child: CustomPaint(painter: _VisualPainter(shape)),
      ),
    );
    if (wrong) tile = ShakeOnce(child: Opacity(opacity: 0.7, child: tile));
    return GestureDetector(
        behavior: HitTestBehavior.opaque, onTap: onTap, child: tile);
  }
}

/// Draws the prototype's SVG shapes (heart, house, star) in a 100x100
/// viewBox, with rotate/mirror transforms like the original.
class _VisualPainter extends CustomPainter {
  _VisualPainter(this.shape);
  final VisualShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    // Fit the 100x100 box inside the cell on the short side and center it,
    // so the shape is never cut off in a wide, short card.
    final scale = min(size.width, size.height) / 100;
    canvas.save();
    canvas.translate((size.width - 100 * scale) / 2,
        (size.height - 100 * scale) / 2);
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
