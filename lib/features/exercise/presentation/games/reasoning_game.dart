import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/audio/sound.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../data/questions_repository.dart';
import '../widgets/question_image.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../exercise_play_screen.dart';
import 'play_widgets.dart';

int _rnd(Random r, int min, int max) => min + r.nextInt(max - min + 1);

List<int> _generateOptions(Random r, int correct, int spread) {
  final opts = <int>{correct};
  var attempts = 0;
  while (opts.length < 4 && attempts < 100) {
    final delta = (r.nextBool() ? -1 : 1) * _rnd(r, 1, spread);
    final wrong = correct + delta;
    if (wrong > 0 && wrong != correct) opts.add(wrong);
    attempts++;
  }
  var f = correct + 1;
  while (opts.length < 4) {
    if (!opts.contains(f)) opts.add(f);
    f++;
  }
  return opts.toList()..shuffle(r);
}

String? _nonEmpty(Object? v) => v is String && v.trim().isNotEmpty ? v : null;

List<String> _optionsAr(Map<String, dynamic> r) {
  final en = (r['options'] as List).map((e) => '$e').toList();
  final ar = r['optionsAR'];
  if (ar is List && ar.length == en.length) {
    return [
      for (var i = 0; i < en.length; i++) _nonEmpty(ar[i]) ?? en[i],
    ];
  }
  return en;
}

class _Question {
  _Question(this.type, this.text, this.textAr, this.options, this.optionsAr,
      this.answerIdx, this.answerIdxAr,
      {this.imagePath = ''});
  final String type;
  final String text, textAr;
  final List<String> options, optionsAr;
  final int answerIdx, answerIdxAr;
  final String imagePath;
}

/// Port of the REASONING game: math / pattern / compare / logic questions,
/// 15s ring timer, 4 options.
class ReasoningGame extends ConsumerStatefulWidget {
  const ReasoningGame({super.key, required this.state, required this.onRound});
  final PlayState state;
  final void Function(bool success) onRound;

  @override
  ConsumerState<ReasoningGame> createState() => _ReasoningGameState();
}

class _ReasoningGameState extends ConsumerState<ReasoningGame> {
  final _rng = Random();
  late _Question q;
  int timeLeft = 15;
  Timer? countdown, timeout;
  int? picked;

  /// Admin-managed logic questions from the `questions` table, merged into
  /// the built-in pool. Loaded once per game; built-ins only when empty.
  static List<_Question>? _remoteLogic;
  static bool _remoteLoaded = false;

  PlayState get s => widget.state;

  @override
  void initState() {
    super.initState();
    q = _gen();
    if (!_remoteLoaded) {
      _remoteLoaded = true;
      final repo = ref.read(questionsRepositoryProvider);
      Future.wait([
        repo.active('reasoning-logic'),
        repo.active('assessment-reasoning'),
      ]).then((lists) {
        // Admin-authored logic rows plus the imported bank's reasoning rows.
        // Rows the bank flagged needsReview are never served.
        _remoteLogic = [
          for (final r in [...lists[0], ...lists[1]])
            if (r['text'] is String &&
                r['options'] is List &&
                r['answer'] is int &&
                r['needsReview'] != true &&
                (r['answer'] as int) >= 0 &&
                (r['answer'] as int) < (r['options'] as List).length)
              _Question(
                'logic',
                r['text'] as String,
                _nonEmpty(r['textAR']) ?? r['text'] as String,
                (r['options'] as List).map((e) => '$e').toList(),
                _optionsAr(r),
                r['answer'] as int,
                r['answer'] as int,
                imagePath: (r['imagePath'] as String?) ?? '',
              ),
        ];
      }).catchError((_) {});
    }
    countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => timeLeft--);
      if (timeLeft <= 0) t.cancel();
    });
    timeout = Timer(const Duration(seconds: 15), () {
      if (!mounted || s.locked) return;
      s.locked = true;
      setState(() => picked = -1); // reveal correct, mark wrong
      ref.read(soundServiceProvider).play(SoundId.wrong);
      widget.onRound(false);
    });
  }

  _Question _gen() {
    final kind = _rnd(_rng, 0, 3);
    switch (kind) {
      case 0:
        final k = _rng.nextDouble();
        int a, b;
        String op;
        int answer;
        if (k < 0.4) {
          a = _rnd(_rng, 8, 45);
          b = _rnd(_rng, 5, 35);
          op = '+';
          answer = a + b;
        } else if (k < 0.75) {
          a = _rnd(_rng, 25, 70);
          b = _rnd(_rng, 5, a - 3);
          op = '−';
          answer = a - b;
        } else {
          a = _rnd(_rng, 2, 9);
          b = _rnd(_rng, 2, 9);
          op = '×';
          answer = a * b;
        }
        final opts = _generateOptions(_rng, answer, 6);
        return _Question('math', '$a $op $b = ?', '$a $op $b = ?',
            [for (final o in opts) '$o'], [for (final o in opts) '$o'],
            opts.indexOf(answer), opts.indexOf(answer));
      case 1:
        final start = _rnd(_rng, 2, 12);
        final step = _rnd(_rng, 2, 8);
        final seq = [
          start,
          start + step,
          start + 2 * step,
          start + 3 * step
        ];
        final answer = start + 4 * step;
        final opts =
            _generateOptions(_rng, answer, max(step + 2, 6));
        final text = '${seq.join(', ')}, ?';
        return _Question('pattern', text, text,
            [for (final o in opts) '$o'], [for (final o in opts) '$o'],
            opts.indexOf(answer), opts.indexOf(answer));
      case 2:
        final a1 = _rnd(_rng, 3, 9), b1 = _rnd(_rng, 3, 9);
        final a2 = _rnd(_rng, 3, 9), b2 = _rnd(_rng, 3, 9);
        final left = a1 * b1, right = a2 * b2;
        final answer = max(left, right);
        final unique = <int>{left, right, left + right, (left - right).abs()}
            .where((v) => v > 0)
            .toList();
        var filler = answer + 1;
        while (unique.length < 4) {
          if (!unique.contains(filler)) unique.add(filler);
          filler++;
        }
        final opts = unique.sublist(0, 4)..shuffle(_rng);
        final text = 'Which is larger? $a1 × $b1  or  $a2 × $b2';
        return _Question('compare', text, text,
            [for (final o in opts) '$o'], [for (final o in opts) '$o'],
            opts.indexOf(answer), opts.indexOf(answer));
      default:
        const pool = [
          (
            'Ali is older than Omar. Omar is older than Hana. Who is youngest?',
            'علي أكبر من عمر. عمر أكبر من هناء. من الأصغر؟',
            ['Ali', 'Omar', 'Hana', 'All equal'],
            ['علي', 'عمر', 'هناء', 'الكل متساوون'],
            2,
            2,
          ),
          (
            'All flowers need water. Rose is a flower. Therefore...',
            'كل الأزهار تحتاج الماء. الوردة زهرة. إذن...',
            [
              'Rose is not a flower',
              'Rose needs water',
              'Rose is a tree',
              'Nothing can be said'
            ],
            ['الوردة ليست زهرة', 'الوردة تحتاج الماء', 'الوردة شجرة', 'لا يمكن استنتاج شيء'],
            1,
            1,
          ),
          (
            'Cat, Dog, Bird. Which one can fly?',
            'قطة، كلب، طائر. أي منهم يمكنه الطيران؟',
            ['Cat', 'Dog', 'Bird', 'All of them'],
            ['قطة', 'كلب', 'طائر', 'كلهم'],
            2,
            2,
          ),
        ];
        final remote = _remoteLogic;
        if (remote != null && remote.isNotEmpty) {
          // Remote bank + built-ins share the pool 50/50 so new admin
          // questions actually show up.
          if (_rng.nextBool()) return remote[_rnd(_rng, 0, remote.length - 1)];
        }
        final p = pool[_rnd(_rng, 0, pool.length - 1)];
        return _Question('logic', p.$1, p.$2, p.$3, p.$4, p.$5, p.$6);
    }
  }

  void _pick(int i, int answerIdx) {
    if (s.locked) return;
    s.locked = true;
    countdown?.cancel();
    timeout?.cancel();
    setState(() => picked = i);
    ref
        .read(soundServiceProvider)
        .play(i == answerIdx ? SoundId.correct : SoundId.wrong);
    widget.onRound(i == answerIdx);
  }

  @override
  void dispose() {
    countdown?.cancel();
    timeout?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final text = q.type == 'logic' && isAr ? q.textAr : q.text;
    final options = q.type == 'logic' && isAr ? q.optionsAr : q.options;
    final answerIdx = q.type == 'logic' && isAr ? q.answerIdxAr : q.answerIdx;
    final badge = switch (q.type) {
      'pattern' => l.plTypePattern,
      'compare' => l.plTypeCompare,
      'logic' => l.plTypeLogic,
      _ => l.plTypeMath,
    };

    final t = context.tokens;
    final small = q.type == 'compare' || q.type == 'logic';
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
      children: [
        // .reasoning-timer-row
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Center(
            child: PlayTimerRing(
                key: const Key('reasoningTimer'),
                secondsLeft: timeLeft,
                total: 15,
                endColor: const Color(0xFFEC4899)),
          ),
        ),
        const SizedBox(height: 12),
        // .reasoning-question-card: white xl card, 4px gradient bar on top
        Container(
          key: const Key('reasoningCard'),
          decoration: BoxDecoration(
            color: OmegaPalette.card,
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
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
              child: Column(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: OmegaPalette.blue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(isAr ? badge : badge.toUpperCase(),
                      key: const Key('reasoningBadge'),
                      style: TextStyle(
                          fontSize: isAr ? 11.5 : 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: isAr ? 0 : 0.4,
                          color: OmegaPalette.blue)),
                ),
                const SizedBox(height: 14),
                if (q.imagePath.isNotEmpty) ...[
                  QuestionImage(path: q.imagePath, height: 180),
                  const SizedBox(height: 14),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    text,
                    key: const Key('reasoningText'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: small ? (isAr ? 19 : 20) : (isAr ? 32 : 34),
                        fontWeight: small ? FontWeight.w700 : FontWeight.w800,
                        letterSpacing: isAr ? 0 : (small ? -0.3 : -1),
                        height: small ? 1.4 : 1.2,
                        color: OmegaPalette.navy,
                        fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                ),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        // .options-grid: two columns, 10px gap
        for (var i = 0; i < options.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
            child: Row(children: [
              for (var j = i; j < i + 2 && j < options.length; j++) ...[
                if (j > i) const SizedBox(width: 10),
                Expanded(
                  child: PlayOptionButton(
                    key: Key('reasoningOpt$j'),
                    label: options[j],
                    fontSize: q.type == 'logic' ? 15 : 20,
                    vPad: q.type == 'logic' ? 14 : 18,
                    locked: picked != null,
                    state: picked == null
                        ? PlayOpt.idle
                        : j == answerIdx
                            ? (picked == j ? PlayOpt.correct : PlayOpt.revealed)
                            : picked == j
                                ? PlayOpt.wrong
                                : PlayOpt.idle,
                    onTap: () => _pick(j, answerIdx),
                  ),
                ),
              ],
            ]),
          ),
      ],
    );
  }
}
