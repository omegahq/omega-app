import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/audio/sound.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../exercise_play_screen.dart';

const _emojiPool = [
  '🍎', '🐱', '🚗', '🌳', '⭐', '🎵', '📚', '⚽',
  '🎈', '🌸', '🔑', '💡', '🎨', '🐟', '🍕', '🌈',
];

const _rounds = [
  (gridCount: 4, cols: 2, hide: 1, time: 5),
  (gridCount: 6, cols: 3, hide: 2, time: 5),
  (gridCount: 6, cols: 3, hide: 2, time: 4),
  (gridCount: 8, cols: 4, hide: 2, time: 4),
  (gridCount: 8, cols: 4, hide: 3, time: 4),
  (gridCount: 8, cols: 4, hide: 3, time: 3),
  (gridCount: 12, cols: 4, hide: 4, time: 3),
  (gridCount: 12, cols: 4, hide: 5, time: 3),
];

/// Port of the MEMORY MATCH game: memorize the grid, then pick the hidden
/// items from a choice row.
class MemoryGame extends ConsumerStatefulWidget {
  const MemoryGame({super.key, required this.state, required this.onRound});
  final PlayState state;
  final void Function(bool success) onRound;

  @override
  ConsumerState<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends ConsumerState<MemoryGame> {
  final _rng = Random();
  late List<String> gridItems;
  late Set<int> hiddenIndices;
  late List<String> targetItems;
  late List<String> choices;
  final selected = <String>{};
  late int targetCount;
  late int memorizeTime;
  bool memorizing = true;
  bool evaluated = false;
  Timer? _timer;
  int secondsLeft = 0;

  PlayState get s => widget.state;

  @override
  void initState() {
    super.initState();
    _build();
    _startMemorize();
  }

  void _build() {
    final config = _rounds[min(s.currentIdx, _rounds.length - 1)];
    final pool = [..._emojiPool]..shuffle(_rng);
    gridItems = pool.sublist(0, config.gridCount);
    final indices = [for (var i = 0; i < config.gridCount; i++) i]
      ..shuffle(_rng);
    hiddenIndices = indices.sublist(0, config.hide).toSet();
    targetItems = [for (final i in hiddenIndices) gridItems[i]];
    final distractors = pool.where((e) => !gridItems.contains(e)).toList();
    choices = [
      ...targetItems,
      ...distractors.sublist(0, max(2, config.hide + 1)),
    ]..shuffle(_rng);
    targetCount = config.hide;
    memorizeTime = config.time;
    s.locked = true;
  }

  void _startMemorize() {
    secondsLeft = memorizeTime;
    _timer = Timer.periodic(const Duration(seconds: 1), (tm) {
      if (!mounted) return tm.cancel();
      setState(() => secondsLeft--);
      // Quiet tick over the last three seconds of the memorize window.
      if (secondsLeft <= 3 && secondsLeft > 0) {
        ref.read(soundServiceProvider).play(SoundId.tick);
      }
      if (secondsLeft <= 0) {
        tm.cancel();
        setState(() {
          memorizing = false;
          s.locked = false;
          s.statusMain = AppLocalizations.of(context).plYourTurn;
        });
      }
    });
  }

  void _tap(String emoji) {
    if (s.locked || evaluated) return;
    setState(() {
      if (selected.contains(emoji)) {
        selected.remove(emoji);
      } else if (selected.length < targetCount) {
        selected.add(emoji);
      }
    });
    if (selected.length == targetCount) _evaluate();
  }

  Future<void> _evaluate() async {
    evaluated = true;
    s.locked = true;
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    final success = selected.length == targetCount &&
        selected.every(targetItems.contains);
    ref
        .read(soundServiceProvider)
        .play(success ? SoundId.correct : SoundId.wrong);
    setState(() => s.statusMain =
        success ? AppLocalizations.of(context).plCorrect : AppLocalizations.of(context).plWrong);
    widget.onRound(success);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final config = _rounds[min(s.currentIdx, _rounds.length - 1)];
    final four = config.cols >= 4;
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
      children: [
        if (memorizing)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Center(
              child: _MemTimer(
                  key: const Key('memTimer'),
                  secondsLeft: secondsLeft,
                  total: memorizeTime),
            ),
          ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: GridView.count(
              crossAxisCount: config.cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (var i = 0; i < gridItems.length; i++)
                  _MemCard(
                    key: ValueKey('memCard${s.currentIdx}_$i'),
                    index: i,
                    hidden: !memorizing && hiddenIndices.contains(i),
                    emoji: gridItems[i],
                    small: four,
                    radius: four ? t.radiusMd : t.radiusLg,
                  ),
              ],
            ),
          ),
        ),
        if (!memorizing) ...[
          const SizedBox(height: 14),
          Text(ar ? l.plPickMissing : l.plPickMissing.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: ar ? 12.5 : 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: ar ? 0 : 0.3,
                  color: OmegaPalette.slate)),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final emoji in choices) _choice(emoji, t),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: OmegaPalette.primary.withValues(alpha: 0.06),
              borderRadius: t.rMd,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${l.plSelectedLabel} ',
                    style: TextStyle(
                        fontSize: ar ? 13.5 : 12.5,
                        fontWeight: FontWeight.w600,
                        color: OmegaPalette.navy)),
                Text('${selected.length}/$targetCount',
                    key: const Key('memCounter'),
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: OmegaPalette.primary)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// .mem-choice: white tile; selected = brand gradient, correct = green,
  /// wrong = red and shakes.
  Widget _choice(String emoji, OmegaTokens t) {
    final sel = selected.contains(emoji);
    final ok = evaluated && sel && targetItems.contains(emoji);
    final bad = evaluated && sel && !targetItems.contains(emoji);
    final gradient = ok
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF22C55E), Color(0xFF4ADE80)])
        : bad
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFEF4444), Color(0xFFF87171)])
            : sel
                ? t.brandGradient
                : null;
    final glow = ok
        ? OmegaPalette.success
        : sel && !bad
            ? OmegaPalette.primary
            : null;
    Widget tile = AnimatedContainer(
      key: Key('memChoice_$emoji'),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      width: 58,
      height: 58,
      transform: Matrix4.translationValues(0, sel && !bad ? -3 : 0, 0),
      decoration: BoxDecoration(
        color: gradient == null ? Colors.white : null,
        gradient: gradient,
        borderRadius: t.rMd,
        border: gradient == null
            ? Border.all(color: OmegaPalette.border, width: 1.5)
            : null,
        boxShadow: glow == null
            ? null
            : [
                BoxShadow(
                    color: glow.withValues(alpha: 0.35),
                    blurRadius: 24,
                    offset: const Offset(0, 10)),
              ],
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: const TextStyle(fontSize: 30)),
    );
    if (bad) {
      // wrongShake: 0, -6, 0, 6, 0 over 0.4 s
      tile = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 400),
        builder: (_, v, c) => Transform.translate(
            offset: Offset(v < 0.25
                ? -6 * (v / 0.25)
                : v < 0.75
                    ? -6 + 12 * ((v - 0.25) / 0.5)
                    : 6 * (1 - (v - 0.75) / 0.25), 0),
            child: c),
        child: tile,
      );
    }
    return GestureDetector(onTap: () => _tap(emoji), child: tile);
  }
}

/// .mem-card: white tile that pops in; a missing item shows a dashed grey
/// tile with a faint "?".
class _MemCard extends StatelessWidget {
  const _MemCard({
    super.key,
    required this.index,
    required this.hidden,
    required this.emoji,
    required this.small,
    required this.radius,
  });
  final int index;
  final bool hidden;
  final String emoji;
  final bool small;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final delay = 50 + index * 50; // nth-child delays, 0.05 s steps
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + delay),
      builder: (_, raw, child) {
        final v = ((raw * (500 + delay) - delay) / 500).clamp(0.0, 1.0);
        final eased = Curves.easeOutBack.transform(v);
        return Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.scale(scale: 0.7 + 0.3 * eased, child: child),
        );
      },
      child: CustomPaint(
        foregroundPainter: hidden
            ? _Dashed(OmegaPalette.border, radius)
            : null,
        child: Container(
          decoration: BoxDecoration(
            color: hidden ? const Color(0x80E2E8F0) : Colors.white,
            borderRadius: BorderRadius.circular(radius),
            border: hidden
                ? null
                : Border.all(color: OmegaPalette.border, width: 1.5),
          ),
          alignment: Alignment.center,
          child: hidden
              ? Text('?',
                  style: TextStyle(
                      fontSize: small ? 22 : 32,
                      fontWeight: FontWeight.w800,
                      color: OmegaPalette.slate.withValues(alpha: 0.35)))
              : Text(emoji, style: TextStyle(fontSize: small ? 28 : 40)),
        ),
      ),
    );
  }
}

class _Dashed extends CustomPainter {
  _Dashed(this.color, this.radius);
  final Color color;
  final double radius;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75), Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 5), paint);
        d += 8;
      }
    }
  }

  @override
  bool shouldRepaint(_Dashed o) => o.color != color || o.radius != radius;
}

/// .mem-timer-wrap: 54px ring, teal gradient stroke on a faint track; the
/// number and ring turn red and the number blinks at 3 s or less.
class _MemTimer extends StatefulWidget {
  const _MemTimer({super.key, required this.secondsLeft, required this.total});
  final int secondsLeft, total;
  @override
  State<_MemTimer> createState() => _MemTimerState();
}

class _MemTimerState extends State<_MemTimer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 600));

  @override
  void didUpdateWidget(_MemTimer old) {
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
                  CustomPaint(painter: _RingPainter(v, warn)),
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
  _RingPainter(this.frac, this.warn);
  final double frac;
  final bool warn;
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
      ring.shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0E9487), Color(0xFF2EC4B6)])
          .createShader(Offset.zero & size);
    }
    canvas.drawArc(rect, -pi / 2, 2 * pi * frac, false, ring);
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.frac != frac || o.warn != warn;
}
