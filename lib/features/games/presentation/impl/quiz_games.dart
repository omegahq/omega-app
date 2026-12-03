import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/omega_tokens.dart';
import '../game_host.dart';
import 'common.dart';

/// One question: [question] is shown big, [options] are the four answers and
/// [answer] indexes the right one. With [hideAfterMs] the question is shown
/// first, then replaced by "❓" and the answers appear (prototype r.t).
class QuizRound {
  const QuizRound({
    required this.question,
    required this.options,
    required this.answer,
    this.hint,
    this.hint2,
    this.hideAfterMs,
  });
  final Widget question;
  final List<Widget> options;
  final int answer;
  final String? hint;
  final String? hint2;
  final int? hideAfterMs;
}

/// Four distinct numbers around [v] (v itself included), shuffled.
({List<int> values, int answer}) numberOptions(
    GameHost h, int v, int spread, int min) {
  final s = <int>{v};
  while (s.length < 4) {
    s.add(max(min, v + h.rnd(spread * 2 + 1) - spread));
  }
  final a = h.shuf(s);
  return (values: a, answer: a.indexOf(v));
}

/// The prototype's qz(): a run of multiple-choice rounds. Win after [goal]
/// right answers, lose after [lives] wrong ones.
class QuizGame extends StatefulWidget {
  const QuizGame({
    super.key,
    required this.host,
    required this.goal,
    required this.lives,
    required this.gen,
  });
  final GameHost host;
  final int goal;
  final int lives;
  final QuizRound Function() gen;

  @override
  State<QuizGame> createState() => _QuizGameState();
}

class _QuizGameState extends State<QuizGame> {
  int _score = 0;
  late int _lives = widget.lives;
  late QuizRound _r = widget.gen();
  bool _hidden = false; // question replaced, options revealed
  int? _picked;
  int _roundNo = 0;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  void _arm() {
    _hidden = false;
    final t = _r.hideAfterMs;
    if (t != null) {
      final round = _roundNo;
      widget.host.after(t, () {
        if (round == _roundNo && _picked == null) setState(() => _hidden = true);
      });
    }
  }

  void _pick(int i) {
    if (_picked != null) return;
    final h = widget.host;
    setState(() => _picked = i);
    final ok = i == _r.answer;
    h.after(700, () {
      if (ok) {
        _score++;
      } else {
        _lives--;
      }
      if (_score >= widget.goal) {
        h.end(true);
      } else if (_lives <= 0) {
        h.end(false);
      } else {
        setState(() {
          _r = widget.gen();
          _picked = null;
          _roundNo++;
          _arm();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = _r;
    final timed = r.hideAfterMs != null;
    final showOptions = !timed || _hidden;
    final hint = timed && _hidden ? (r.hint2 ?? r.hint) : r.hint;
    return Column(
      children: [
        GInfo('$_score/${widget.goal}   ${'❤️' * max(_lives, 0)}', small: hint),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Center(
            child: timed && _hidden
                ? const Text('❓',
                    style: TextStyle(fontSize: 56, fontWeight: FontWeight.w800))
                : DefaultTextStyle.merge(
                    style: const TextStyle(
                        fontSize: 56,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        color: OmegaPalette.navy),
                    textAlign: TextAlign.center,
                    child: r.question,
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Visibility(
          visible: showOptions,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.1,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var i = 0; i < r.options.length; i++)
                  _Option(
                    key: Key('opt_$i'),
                    state: _picked == null
                        ? 0
                        : i == r.answer
                            ? 1
                            : i == _picked
                                ? 2
                                : 0,
                    onTap: showOptions ? () => _pick(i) : null,
                    child: r.options[i],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({super.key, required this.state, required this.child, this.onTap});
  final int state; // 0 plain, 1 good, 2 bad
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final good = state == 1, bad = state == 2;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: good
              ? OmegaPalette.success.withValues(alpha: 0.18)
              : bad
                  ? OmegaPalette.error.withValues(alpha: 0.15)
                  : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            width: 2,
            color: good
                ? OmegaPalette.success
                : bad
                    ? OmegaPalette.error
                    : OmegaPalette.border,
          ),
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(
              fontSize: 26, fontWeight: FontWeight.w800, color: OmegaPalette.navy),
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      ),
    );
  }
}

Widget _text(String s) => Text(s);

/// Math Sprint: + and - first, x from level 3.
class MathSprintGame extends StatelessWidget {
  const MathSprintGame({super.key, required this.host});
  final GameHost host;

  @override
  Widget build(BuildContext context) {
    final lv = host.level;
    final m = 6 + lv * 5;
    return QuizGame(
      host: host,
      goal: min(4 + lv, 10),
      lives: 3,
      gen: () {
        var x = host.rnd(m) + 2, y = host.rnd(m) + 2;
        final o = host.rnd(lv > 2 ? 3 : 2);
        int v;
        if (o == 1) {
          if (y > x) {
            final z = x;
            x = y;
            y = z;
          }
          v = x - y;
        } else if (o == 2) {
          x = host.rnd(8) + 2;
          y = host.rnd(min(lv + 3, 9)) + 2;
          v = x * y;
        } else {
          v = x + y;
        }
        final op = numberOptions(host, v, 5, 0);
        return QuizRound(
          question: Text('$x ${['+', '−', '×'][o]} $y'),
          options: [for (final n in op.values) _text('$n')],
          answer: op.answer,
        );
      },
    );
  }
}

/// Number Pattern: arithmetic runs, and doubling-type runs from level 3.
class NumberPatternGame extends StatelessWidget {
  const NumberPatternGame({super.key, required this.host});
  final GameHost host;

  @override
  Widget build(BuildContext context) {
    final lv = host.level;
    return QuizGame(
      host: host,
      goal: min(3 + lv, 8),
      lives: 2,
      gen: () {
        final t = <int>[];
        if (lv < 3 || host.rnd(2) == 1) {
          final s = host.rnd(9) + 1, d = host.rnd(4) + 2;
          for (var i = 0; i < 5; i++) {
            t.add(s + i * d);
          }
        } else {
          final s = host.rnd(3) + 1, d = host.rnd(2) + 2;
          for (var i = 0; i < 5; i++) {
            t.add(s * pow(d, i).toInt());
          }
        }
        final op = numberOptions(host, t[4], 6, 1);
        return QuizRound(
          question: Text('${t.take(4).join(' · ')} · ?',
              style: const TextStyle(fontSize: 34)),
          hint: host.t('What comes next?', 'إيه الرقم الجاي؟'),
          options: [for (final n in op.values) _text('$n')],
          answer: op.answer,
        );
      },
    );
  }
}

const _oddGroups = [
  ['🍎', '🍌', '🍇', '🍓', '🍒', '🍉'],
  ['🐱', '🐶', '🐰', '🦁', '🐼', '🐸'],
  ['🚗', '🚌', '🚲', '✈️', '🚀', '🚂'],
  ['⚽', '🏀', '🎾', '🏈', '🏐', '🎱'],
  ['🌹', '🌻', '🌷', '🌵', '🌴', '🍀'],
  ['👕', '👖', '👟', '🧢', '🧣', '🧤'],
];

/// Odd One Out: three from one group, one from another.
class OddOneOutGame extends StatelessWidget {
  const OddOneOutGame({super.key, required this.host});
  final GameHost host;

  @override
  Widget build(BuildContext context) => QuizGame(
        host: host,
        goal: min(4 + host.level, 10),
        lives: 2,
        gen: () {
          final k = host.shuf([0, 1, 2, 3, 4, 5]);
          final odd = host.shuf(_oddGroups[k[1]]).first;
          final a = host.shuf([...host.shuf(_oddGroups[k[0]]).take(3), odd]);
          return QuizRound(
            question: const Text('🤔'),
            hint: host.t('Which one is different?', 'أنهي واحد مختلف؟'),
            options: [for (final e in a) _text(e)],
            answer: a.indexOf(odd),
          );
        },
      );
}

const _recallEmoji = [
  '🍎', '🐱', '🌙', '⭐', '🌸', '🚗', '🎈', '🍋', '🐶', '🎁', '⚽', '🏠', '🔔', '🍕', '🎸', '🦋',
];

/// Was It There?: memorise a row of emoji, then pick the one that was in it.
class WasItThereGame extends StatelessWidget {
  const WasItThereGame({super.key, required this.host});
  final GameHost host;

  @override
  Widget build(BuildContext context) {
    final n = min(2 + host.level, 6);
    return QuizGame(
      host: host,
      goal: min(2 + host.level, 6),
      lives: 2,
      gen: () {
        final s = host.shuf(_recallEmoji);
        final shown = s.take(n).toList();
        final ans = shown[host.rnd(n)];
        final a = host.shuf([ans, ...s.skip(n).take(3)]);
        return QuizRound(
          question: Text(shown.join(),
              style: TextStyle(fontSize: n > 4 ? 34 : 44, letterSpacing: 6)),
          hideAfterMs: 1400 + n * 700,
          hint: host.t('Memorize them…', 'احفظهم…'),
          hint2: host.t('Which one was there?', 'أنهي واحد كان موجود؟'),
          options: [for (final e in a) _text(e)],
          answer: a.indexOf(ans),
        );
      },
    );
  }
}

/// Quick Count: count a row of one emoji before it disappears.
class QuickCountGame extends StatelessWidget {
  const QuickCountGame({super.key, required this.host});
  final GameHost host;

  @override
  Widget build(BuildContext context) {
    const emoji = ['⭐', '🍎', '🎈', '🐟', '🌸'];
    return QuizGame(
      host: host,
      goal: min(3 + host.level, 8),
      lives: 2,
      gen: () {
        final n = min(host.rnd(3) + 2 + host.level, 16);
        final e = emoji[host.rnd(5)];
        final op = numberOptions(host, n, 3, 1);
        return QuizRound(
          question: Text(List.filled(n, e).join(' '),
              style: const TextStyle(fontSize: 30, height: 1.4)),
          hideAfterMs: 1600 + n * 180,
          hint: host.t('Count them fast!', 'عدّهم بسرعة!'),
          hint2: host.t('How many were there?', 'كان فيه كام واحد؟'),
          options: [for (final v in op.values) _text('$v')],
          answer: op.answer,
        );
      },
    );
  }
}

const _inkColors = [
  (Color(0xFFEF4444), 'Red', 'أحمر'),
  (Color(0xFF3B82F6), 'Blue', 'أزرق'),
  (Color(0xFF22C55E), 'Green', 'أخضر'),
  (Color(0xFFFBBF24), 'Yellow', 'أصفر'),
];

/// Color Trick (Stroop): the word names one colour, the ink is another. Pick
/// the swatch that matches the INK.
class ColorTrickGame extends StatelessWidget {
  const ColorTrickGame({super.key, required this.host});
  final GameHost host;

  @override
  Widget build(BuildContext context) => QuizGame(
        host: host,
        goal: min(4 + host.level, 10),
        lives: 2,
        gen: () {
          final w = host.rnd(4);
          final k = (w + 1 + host.rnd(3)) % 4;
          final a = host.shuf([0, 1, 2, 3]);
          return QuizRound(
            question: Text(
              host.t(_inkColors[w].$2, _inkColors[w].$3),
              key: const Key('stroopWord'),
              style: TextStyle(fontSize: 46, color: _inkColors[k].$1),
            ),
            hint: host.t('Tap the INK color, not the word',
                'اختار لون الحبر مش الكلمة'),
            options: [
              for (final i in a)
                Container(
                  key: Key('swatch_$i'),
                  width: 80,
                  height: 34,
                  decoration: BoxDecoration(
                    color: _inkColors[i].$1,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
            ],
            answer: a.indexOf(k),
          );
        },
      );
}
