import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/audio/sound.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../exercise_play_screen.dart';

class _TargetType {
  const _TargetType(this.id, this.shape, this.color);
  final String id, shape;
  final Color color;
}

const _targets = [
  _TargetType('red-circles', 'circle', Color(0xFFEF4444)),
  _TargetType('blue-squares', 'square', Color(0xFF3B82F6)),
  _TargetType('green-triangles', 'triangle', Color(0xFF22C55E)),
  _TargetType('yellow-circles', 'circle', Color(0xFFFBBF24)),
  _TargetType('purple-squares', 'square', Color(0xFF8B5CF6)),
];

class _Shape {
  _Shape(this.shape, this.color, this.isTarget, this.x, this.y, this.size);
  final String shape;
  final Color color;
  final bool isTarget;
  final double x, y, size;
  bool gone = false;
}

/// Port of the ATTENTION game: shapes spawn every 750ms; tap only the target
/// type. 30 seconds, accuracy = hits / (hits + missed targets).
class AttentionGame extends ConsumerStatefulWidget {
  const AttentionGame(
      {super.key, required this.state, required this.onFinish});
  final PlayState state;
  final void Function(int hits, int missed, int wrongTaps) onFinish;

  @override
  ConsumerState<AttentionGame> createState() => _AttentionGameState();
}

class _AttentionGameState extends ConsumerState<AttentionGame> {
  final _rng = Random();
  late _TargetType target;
  final shapes = <_Shape>[];
  Timer? spawnTimer, clockTimer, expiryTimer;
  int timeLeft = 30;
  int hits = 0, missed = 0, wrongTaps = 0;

  @override
  void initState() {
    super.initState();
    target = _targets[_rng.nextInt(_targets.length)];
    widget.state.statusMain = '';
    spawnTimer = Timer.periodic(
        const Duration(milliseconds: 750), (_) => _spawn());
    for (var i = 0; i < 3; i++) {
      Timer(Duration(milliseconds: i * 200), _spawn);
    }
    clockTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => timeLeft--);
      if (timeLeft <= 0) _end();
    });
    expiryTimer = Timer.periodic(const Duration(milliseconds: 300), (_) {
      // shape lifetime 1500ms
    });
  }

  void _spawn() {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final areaW = box.size.width;
    final areaH = box.size.height - 60;
    if (areaW < 50 || areaH < 50) return;
    final isTarget = _rng.nextDouble() < 0.4;
    String shape;
    Color color;
    double size;
    if (isTarget) {
      shape = target.shape;
      color = target.color;
      size = 52;
    } else {
      final d = _targets.where((t) => t.id != target.id).toList();
      final r = d[_rng.nextInt(d.length)];
      shape = r.shape;
      color = r.color;
      size = 48;
    }
    const pad = 8.0;
    final x = pad + _rng.nextDouble() * max(areaW - size - pad * 2, 1);
    final y = pad + _rng.nextDouble() * max(areaH - size - pad * 2, 1);
    final sh = _Shape(shape, color, isTarget, x, y, size);
    setState(() => shapes.add(sh));
    Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      if (!sh.gone && sh.isTarget) missed++;
      setState(() => shapes.remove(sh));
    });
  }

  void _tapShape(_Shape sh) {
    if (sh.gone) return;
    sh.gone = true;
    setState(() {
      shapes.remove(sh);
      if (sh.isTarget) {
        hits++;
        widget.state.score += 5;
        widget.state.correctCount = hits;
      } else {
        wrongTaps++;
      }
    });
    ref
        .read(soundServiceProvider)
        .play(sh.isTarget ? SoundId.correct : SoundId.wrong);
  }

  void _end() {
    spawnTimer?.cancel();
    clockTimer?.cancel();
    expiryTimer?.cancel();
    widget.onFinish(hits, missed, wrongTaps);
  }

  @override
  void dispose() {
    spawnTimer?.cancel();
    clockTimer?.cancel();
    expiryTimer?.cancel();
    super.dispose();
  }

  String _targetLabel(AppLocalizations l) => switch (target.id) {
        'red-circles' => l.plRedCircles,
        'blue-squares' => l.plBlueSquares,
        'green-triangles' => l.plGreenTriangles,
        'yellow-circles' => l.plYellowCircles,
        _ => l.plPurpleSquares,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: OmegaPalette.card,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: OmegaPalette.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ShapeIcon(shape: target.shape, color: target.color, size: 16),
                const SizedBox(width: 8),
                Text(_targetLabel(l),
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(width: 10),
                Text('${timeLeft}s',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: timeLeft <= 5
                                ? OmegaPalette.error
                                : OmegaPalette.primary)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (context, _) => Stack(
              children: [
                for (final sh in shapes)
                  Positioned(
                    left: sh.x,
                    top: sh.y,
                    child: GestureDetector(
                      onTap: () => _tapShape(sh),
                      child: _ShapeIcon(
                          shape: sh.shape, color: sh.color, size: sh.size),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ShapeIcon extends StatelessWidget {
  const _ShapeIcon(
      {required this.shape, required this.color, required this.size});
  final String shape;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ShapePainter(shape, color),
    );
  }
}

class _ShapePainter extends CustomPainter {
  _ShapePainter(this.shape, this.color);
  final String shape;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    switch (shape) {
      case 'circle':
        canvas.drawCircle(
            Offset(size.width / 2, size.height / 2), size.width / 2, paint);
      case 'square':
        canvas.drawRRect(
            RRect.fromRectAndRadius(Offset.zero & size,
                Radius.circular(size.width * 0.2)),
            paint);
      case 'triangle':
        final p = Path()
          ..moveTo(size.width / 2, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
        canvas.drawPath(p, paint);
    }
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.shape != shape || old.color != color;
}
