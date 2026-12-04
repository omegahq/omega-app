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

  /// in (spawn pop), hit (pops big and fades), wrong (shake), out (fades).
  String phase = 'in';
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
  final _areaKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    target = _targets[_rng.nextInt(_targets.length)];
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
    final box = _areaKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final areaW = box.size.width;
    final areaH = box.size.height;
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
      if (!mounted || sh.gone) return;
      sh.gone = true;
      if (sh.isTarget) missed++;
      setState(() => sh.phase = 'out');
      Timer(const Duration(milliseconds: 300), () {
        if (mounted) setState(() => shapes.remove(sh));
      });
    });
  }

  void _tapShape(_Shape sh) {
    if (sh.gone) return;
    sh.gone = true;
    setState(() {
      if (sh.isTarget) {
        hits++;
        widget.state.score += 5;
        widget.state.correctCount = hits;
        sh.phase = 'hit';
      } else {
        wrongTaps++;
        sh.phase = 'wrong';
      }
    });
    // hit: removed after 0.4 s. Wrong tap: shakes 0.3 s, then fades 0.3 s.
    Timer(Duration(milliseconds: sh.isTarget ? 400 : 300), () {
      if (!mounted) return;
      if (sh.isTarget) {
        setState(() => shapes.remove(sh));
      } else {
        setState(() => sh.phase = 'out');
        Timer(const Duration(milliseconds: 300), () {
          if (mounted) setState(() => shapes.remove(sh));
        });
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
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
      child: Column(
        children: [
          // .attn-target-reminder
          Container(
            key: const Key('attnReminder'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: OmegaPalette.primary.withValues(alpha: 0.06),
              borderRadius: t.rMd,
              border: Border.all(
                  color: OmegaPalette.primary.withValues(alpha: 0.12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ShapeIcon(shape: target.shape, color: target.color, size: 16),
                const SizedBox(width: 8),
                Text(_targetLabel(l),
                    style: TextStyle(
                        fontSize: ar ? 13 : 12,
                        fontWeight: FontWeight.w700,
                        color: OmegaPalette.navy)),
                const SizedBox(width: 10),
                // The prototype has no countdown readout; kept so the 30 s
                // limit is visible.
                Text('${timeLeft}s',
                    key: const Key('attnTime'),
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: timeLeft <= 5
                            ? OmegaPalette.error
                            : OmegaPalette.primary)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // .attn-play-area: white xl card, shapes clipped inside
          Expanded(
            child: Container(
              key: _areaKey,
              decoration: BoxDecoration(
                color: OmegaPalette.card,
                borderRadius: t.rXl,
                border: Border.all(color: OmegaPalette.border, width: 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  for (final sh in shapes)
                    Positioned(
                      key: ObjectKey(sh),
                      left: sh.x,
                      top: sh.y,
                      child: _ShapeView(
                        key: const Key('attnShape'),
                        shape: sh,
                        onTap: () => _tapShape(sh),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One shape with the prototype's animations: shapeIn (scale 0 to 1 with a
/// 30 degree untwist), hitPop (1 to 2.2 and fade), wrongShake, shapeOut.
class _ShapeView extends StatefulWidget {
  const _ShapeView({super.key, required this.shape, required this.onTap});
  final _Shape shape;
  final VoidCallback onTap;
  @override
  State<_ShapeView> createState() => _ShapeViewState();
}

class _ShapeViewState extends State<_ShapeView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 350))
    ..forward();
  String _phase = 'in';

  @override
  void didUpdateWidget(_ShapeView old) {
    super.didUpdateWidget(old);
    final p = widget.shape.phase;
    if (p == _phase) return;
    _phase = p;
    _c.duration = Duration(
        milliseconds: switch (p) { 'hit' => 400, 'wrong' => 400, _ => 300 });
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sh = widget.shape;
    final icon = Container(
      decoration: sh.shape == 'triangle'
          ? null
          : BoxDecoration(boxShadow: [
              BoxShadow(
                  color: sh.color.withValues(alpha: 0.33),
                  blurRadius: 14,
                  offset: const Offset(0, 4)),
            ], borderRadius: BorderRadius.circular(
                sh.shape == 'circle' ? sh.size : sh.size * 0.2)),
      child: _ShapeIcon(shape: sh.shape, color: sh.color, size: sh.size),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _phase == 'in' ? widget.onTap : null,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          final v = _c.value;
          switch (_phase) {
            case 'hit':
              final scale = v < 0.5 ? 1 + 1.0 * v : 1.5 + 1.4 * (v - 0.5);
              final op = v < 0.5 ? 1 - 0.2 * v : 0.95 - 1.9 * (v - 0.5);
              return Opacity(
                  opacity: op.clamp(0.0, 1.0),
                  child: Transform.scale(scale: scale, child: child));
            case 'wrong':
              final dx = v < 0.25
                  ? -6 * (v / 0.25)
                  : v < 0.75
                      ? -6 + 12 * ((v - 0.25) / 0.5)
                      : 6 * (1 - (v - 0.75) / 0.25);
              return Transform.translate(offset: Offset(dx, 0), child: child);
            case 'out':
              return Opacity(
                  opacity: 1 - v,
                  child: Transform.scale(scale: 1 + 0.4 * v, child: child));
            default:
              final e = Curves.easeOutBack.transform(v);
              return Opacity(
                  opacity: v.clamp(0.0, 1.0),
                  child: Transform.rotate(
                      angle: -0.5236 * (1 - e),
                      child: Transform.scale(scale: e, child: child)));
          }
        },
        child: icon,
      ),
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
