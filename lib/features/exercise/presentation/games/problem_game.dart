import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/audio/sound.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../exercise_play_screen.dart';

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
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < min(attempt, 3)
                      ? OmegaPalette.error
                      : OmegaPalette.border,
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: OmegaPalette.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: OmegaPalette.border),
          ),
          child: Text(
            p.seq,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 14),
        if (attempt == 1 && !done && !revealed)
          _Banner(
              color: OmegaPalette.warning,
              text: AppLocalizations.of(context).pgTryAgain),
        if (attempt >= 2)
          _Banner(
              color: OmegaPalette.blue,
              text: p.hint1(AppLocalizations.of(context))),
        if (attempt >= 3)
          _Banner(
              color: OmegaPalette.blue,
              text: p.hint2(AppLocalizations.of(context))),
        if (revealed)
          _Banner(
              color: OmegaPalette.success,
              text: p.explain(AppLocalizations.of(context))),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.4,
          children: [
            for (final val in p.options)
              _ProblemOpt(
                label: '$val',
                isAnswer: val == p.answer,
                wrong: wrongPicks.contains(val),
                revealed: revealed,
                done: done,
                onTap: () => _pick(val),
              ),
          ],
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.color, required this.text});
  final Color color;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: color, fontWeight: FontWeight.w600)),
      );
}

class _ProblemOpt extends StatelessWidget {
  const _ProblemOpt({
    required this.label,
    required this.isAnswer,
    required this.wrong,
    required this.revealed,
    required this.done,
    required this.onTap,
  });
  final String label;
  final bool isAnswer, wrong, revealed, done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final showCorrect = (done && isAnswer) || (revealed && isAnswer);
    final (bg, border, fg) = showCorrect
        ? (OmegaPalette.success.withValues(alpha: 0.14), OmegaPalette.success,
            OmegaPalette.success)
        : wrong
            ? (OmegaPalette.error.withValues(alpha: 0.10), OmegaPalette.error,
                OmegaPalette.error)
            : (OmegaPalette.card, OmegaPalette.border, OmegaPalette.navy);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: wrong || done || revealed ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border, width: 1.6),
          ),
          alignment: Alignment.center,
          child: Text(label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800, color: fg)),
        ),
      ),
    );
  }
}
