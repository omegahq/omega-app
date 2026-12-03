import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/audio/sound.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../exercise_play_screen.dart';
import 'play_widgets.dart';

int _rnd(Random r, int min, int max) => min + r.nextInt(max - min + 1);

class _Problem {
  const _Problem(this.seq, this.answer, this.options, this.multiply, this.n,
      this.last);
  final String seq;
  final int answer;
  final List<int> options;

  /// false: each number adds [n]; true: each number is multiplied by [n].
  final bool multiply;
  final int n, last;

  String hint1(AppLocalizations l) =>
      multiply ? l.pgHintRelation : l.pgHintDifference;
  String hint2(AppLocalizations l) =>
      multiply ? l.pgHintMultiply('$n') : l.pgHintAdd('$n');
  String explain(AppLocalizations l) => multiply
      ? l.pgExplainMultiply('$n', '$last', '$answer')
      : l.pgExplainAdd('$n', '$last', '$answer');
}

/// Port of the PROBLEM game: number-sequence puzzles with up to 4 attempts,
/// progressive hints, and an explanation on reveal.
class ProblemGame extends ConsumerStatefulWidget {
  const ProblemGame({super.key, required this.state, required this.onRound});
  final PlayState state;
  final void Function(bool success) onRound;

  @override
  ConsumerState<ProblemGame> createState() => _ProblemGameState();
}

class _ProblemGameState extends ConsumerState<ProblemGame> {
  final _rng = Random();
  late _Problem p;
  int attempt = 0;
  final wrongPicks = <int>{};
  bool revealed = false;
  bool done = false;

  PlayState get s => widget.state;

  @override
  void initState() {
    super.initState();
    p = _gen();
  }

  _Problem _gen() {
    if (_rng.nextBool()) {
      final start = _rnd(_rng, 2, 12);
      final step = _rnd(_rng, 2, 8);
      final seq = [start, start + step, start + 2 * step, start + 3 * step];
      final answer = start + 4 * step;
      return _Problem(
        '${seq.join(', ')}, ?',
        answer,
        _options(answer, max(step + 2, 6)),
        false,
        step,
        seq[3],
      );
    }
    final start = _rnd(_rng, 1, 3);
    final mult = _rnd(_rng, 2, 3);
    final seq = [
      start,
      start * mult,
      start * mult * mult,
      start * mult * mult * mult
    ];
    final answer = start * pow(mult, 4).toInt();
    return _Problem(
      '${seq.join(', ')}, ?',
      answer,
      _options(answer, max(mult * 3, 4)),
      true,
      mult,
      seq[3],
    );
  }

  List<int> _options(int correct, int spread) {
    final opts = <int>{correct};
    var attempts = 0;
    while (opts.length < 4 && attempts < 100) {
      final delta = (_rng.nextBool() ? -1 : 1) * _rnd(_rng, 1, spread);
      final wrong = correct + delta;
      if (wrong > 0 && wrong != correct) opts.add(wrong);
      attempts++;
    }
    var f = correct + 1;
    while (opts.length < 4) {
      if (!opts.contains(f)) opts.add(f);
      f++;
    }
    return opts.toList()..shuffle(_rng);
  }

  void _pick(int val) {
    if (done || revealed || wrongPicks.contains(val)) return;
    if (val == p.answer) {
      done = true;
      setState(() {});
      ref.read(soundServiceProvider).play(SoundId.correct);
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) widget.onRound(true);
      });
      return;
    }
    setState(() {
      wrongPicks.add(val);
      attempt++;
      if (attempt >= 4) revealed = true;
    });
    ref.read(soundServiceProvider).play(SoundId.wrong);
    if (revealed) {
      Future.delayed(const Duration(milliseconds: 2500), () {
        if (mounted) widget.onRound(false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final t = context.tokens;
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
      children: [
        // .problem-card: white xl card, 4px gradient bar on top
        Container(
          key: const Key('problemCard'),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: t.rXl,
            border: Border.all(color: OmegaPalette.border, width: 1.5),
            boxShadow: [
              BoxShadow(
                  color: OmegaPalette.navy.withValues(alpha: 0.04),
                  blurRadius: 24,
                  offset: const Offset(0, 8)),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 4,
              child: DecoratedBox(
                  decoration: BoxDecoration(gradient: t.brandGradient)),
            ),
            Padding(
              padding: const EdgeInsets.all(20).copyWith(left: 18, right: 18),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: OmegaPalette.purple.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                          ar ? l.plTypePattern : l.plTypePattern.toUpperCase(),
                          key: const Key('problemBadge'),
                          style: TextStyle(
                              fontSize: ar ? 11.5 : 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: ar ? 0 : 0.4,
                              color: OmegaPalette.purple)),
                    ),
                    const SizedBox(height: 10),
                    Text(l.plProblemTitle,
                        style: TextStyle(
                            fontSize: ar ? 15.5 : 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: ar ? 0 : -0.2,
                            height: 1.4,
                            color: OmegaPalette.navy)),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Center(
                          child: _Sequence(text: p.seq, ar: ar)),
                    ),
                  ]),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        // .attempts
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(l.plAttemptsLabel,
                  style: TextStyle(
                      fontSize: ar ? 12 : 11,
                      fontWeight: FontWeight.w600,
                      color: OmegaPalette.slate)),
              const SizedBox(width: 10),
              for (var i = 0; i < 3; i++)
                AnimatedContainer(
                  key: Key('attemptDot$i'),
                  duration: const Duration(milliseconds: 300),
                  width: 10,
                  height: 10,
                  margin: EdgeInsets.only(left: i == 0 ? 0 : 6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < min(attempt, 3)
                        ? OmegaPalette.error
                        : OmegaPalette.primary.withValues(alpha: 0.15),
                    border: Border.all(
                        color: i < min(attempt, 3)
                            ? OmegaPalette.error
                            : OmegaPalette.primary.withValues(alpha: 0.25),
                        width: 1.5),
                    boxShadow: i < min(attempt, 3)
                        ? [
                            BoxShadow(
                                color:
                                    OmegaPalette.error.withValues(alpha: 0.4),
                                blurRadius: 8)
                          ]
                        : null,
                  ),
                ),
            ],
          ),
        ),
        // try-again banner, hints and explanation (animated in)
        AnimatedSize(
          duration: const Duration(milliseconds: 400),
          curve: const Cubic(0.65, 0, 0.35, 1),
          alignment: Alignment.topCenter,
          child: Column(children: [
            if (attempt == 1 && !done && !revealed)
              _Reveal(
                  key: const Key('tryBanner'),
                  child: _TryBanner(text: l.pgTryAgain, ar: ar)),
            if (attempt >= 2)
              _Reveal(
                  key: const Key('hint1'),
                  child: _HintBox(
                      kind: _HintKind.one,
                      label: l.plHint1Label,
                      text: p.hint1(l),
                      ar: ar)),
            if (attempt >= 3)
              _Reveal(
                  key: const Key('hint2'),
                  child: _HintBox(
                      kind: _HintKind.two,
                      label: l.plHint2Label,
                      text: p.hint2(l),
                      ar: ar)),
            if (revealed)
              _Reveal(
                  key: const Key('explainBox'),
                  child: _HintBox(
                      kind: _HintKind.explain,
                      label: l.plExplainLabel,
                      text: p.explain(l),
                      ar: ar)),
          ]),
        ),
        // .options-grid
        for (var i = 0; i < p.options.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: 12 - (i == 0 ? 0 : 2)),
            child: Row(children: [
              for (var j = i; j < i + 2 && j < p.options.length; j++) ...[
                if (j > i) const SizedBox(width: 10),
                Expanded(child: _option(p.options[j])),
              ],
            ]),
          ),
      ],
    );
  }

  Widget _option(int val) {
    final isAnswer = val == p.answer;
    final state = (done || revealed) && isAnswer
        ? (revealed ? PlayOpt.revealed : PlayOpt.correct)
        : wrongPicks.contains(val)
            ? PlayOpt.wrong
            : PlayOpt.idle;
    return PlayOptionButton(
      key: Key('problemOpt$val'),
      label: '$val',
      state: state,
      // after the 4th miss every idle option dims and stops taking taps
      locked: revealed,
      onTap: () => _pick(val),
    );
  }
}

/// Fades and slides a box in over 0.4 s (opacity 0 to 1, up 8px).
class _Reveal extends StatelessWidget {
  const _Reveal({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 400),
          curve: const Cubic(0.65, 0, 0.35, 1),
          builder: (_, v, c) => Opacity(
              opacity: v,
              child: Transform.translate(offset: Offset(0, -8 * (1 - v)), child: c)),
          child: child,
        ),
      );
}

/// .p-sequence: big digits, with the "?" as a blinking purple blank that
/// has a dashed underline.
class _Sequence extends StatefulWidget {
  const _Sequence({required this.text, required this.ar});
  final String text;
  final bool ar;
  @override
  State<_Sequence> createState() => _SequenceState();
}

class _SequenceState extends State<_Sequence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: widget.ar ? 0 : 1.5,
        height: 1.4,
        color: OmegaPalette.navy,
        fontFeatures: const [FontFeature.tabularFigures()]);
    final i = widget.text.indexOf('?');
    if (i < 0) {
      return Text(widget.text, textAlign: TextAlign.center, style: style);
    }
    return Text.rich(
      TextSpan(style: style, children: [
        TextSpan(text: widget.text.substring(0, i)),
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) => Opacity(
              opacity: 1 - 0.5 * _c.value,
              child: CustomPaint(
                key: const Key('problemBlank'),
                painter: _DashedUnderline(OmegaPalette.purple),
                child: Container(
                  constraints: const BoxConstraints(minWidth: 46),
                  padding: const EdgeInsets.fromLTRB(6, 0, 6, 3),
                  alignment: Alignment.center,
                  child: Text('?',
                      style: style.copyWith(color: OmegaPalette.purple)),
                ),
              ),
            ),
          ),
        ),
        TextSpan(text: widget.text.substring(i + 1)),
      ]),
      textAlign: TextAlign.center,
    );
  }
}

class _DashedUnderline extends CustomPainter {
  _DashedUnderline(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3;
    final y = size.height - 1.5;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, y), Offset(min(x + 6, size.width), y), paint);
      x += 9;
    }
  }

  @override
  bool shouldRepaint(_DashedUnderline o) => o.color != color;
}

/// .try-again-banner: red tint, dashed red border, icon and text.
class _TryBanner extends StatelessWidget {
  const _TryBanner({required this.text, required this.ar});
  final String text;
  final bool ar;
  @override
  Widget build(BuildContext context) => CustomPaint(
        foregroundPainter: _DashedRRect(
            OmegaPalette.error.withValues(alpha: 0.4), context.tokens.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: OmegaPalette.error.withValues(alpha: 0.10),
            borderRadius: context.tokens.rMd,
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.error_outline_rounded,
                size: 14, color: OmegaPalette.error),
            const SizedBox(width: 8),
            Flexible(
              child: Text(text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: ar ? 13.5 : 12.5,
                      fontWeight: FontWeight.w600,
                      color: OmegaPalette.error)),
            ),
          ]),
        ),
      );
}

class _DashedRRect extends CustomPainter {
  _DashedRRect(this.color, this.radius);
  final Color color;
  final double radius;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5), Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 4), paint);
        d += 7;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRect o) => o.color != color || o.radius != radius;
}

enum _HintKind { one, two, explain }

/// .hint-box: tinted gradient box with a 26px icon tile, a label and text.
class _HintBox extends StatelessWidget {
  const _HintBox(
      {required this.kind,
      required this.label,
      required this.text,
      required this.ar});
  final _HintKind kind;
  final String label, text;
  final bool ar;

  @override
  Widget build(BuildContext context) {
    const amber = Color(0xFFF59E0B), yellow = Color(0xFFFBBF24);
    final explain = kind == _HintKind.explain;
    final gradient = switch (kind) {
      _HintKind.one => LinearGradient(colors: [
          yellow.withValues(alpha: 0.12),
          amber.withValues(alpha: 0.08)
        ], begin: Alignment.topLeft, end: Alignment.bottomRight),
      _HintKind.two => LinearGradient(colors: [
          amber.withValues(alpha: 0.16),
          yellow.withValues(alpha: 0.10)
        ], begin: Alignment.topLeft, end: Alignment.bottomRight),
      _HintKind.explain => LinearGradient(colors: [
          OmegaPalette.primary.withValues(alpha: 0.10),
          OmegaPalette.blue.withValues(alpha: 0.10)
        ], begin: Alignment.topLeft, end: Alignment.bottomRight),
    };
    final border = switch (kind) {
      _HintKind.one => amber.withValues(alpha: 0.3),
      _HintKind.two => amber.withValues(alpha: 0.4),
      _HintKind.explain => OmegaPalette.primary.withValues(alpha: 0.25),
    };
    final icon = switch (kind) {
      _HintKind.one => Icons.lightbulb_outline_rounded,
      _HintKind.two => Icons.help_outline_rounded,
      _HintKind.explain => Icons.menu_book_outlined,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: context.tokens.rMd,
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: explain
                ? context.tokens.brandGradient
                : const LinearGradient(
                    colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
          ),
          child: Icon(icon, size: 14, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ar ? label : label.toUpperCase(),
                    style: TextStyle(
                        fontSize: ar ? 11 : 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: ar ? 0 : 0.5,
                        color: explain
                            ? OmegaPalette.primary
                            : OmegaPalette.warning)),
                const SizedBox(height: 2),
                Text(text,
                    style: TextStyle(
                        fontSize: ar ? 13.5 : 12.5,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                        color: OmegaPalette.navy)),
              ]),
        ),
      ]),
    );
  }
}
