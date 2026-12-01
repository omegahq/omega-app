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

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Row(
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: OmegaPalette.blue.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(badge,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: OmegaPalette.blue, fontWeight: FontWeight.w700)),
            ),
            const Spacer(),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    value: timeLeft / 15,
                    strokeWidth: 4,
                    color: timeLeft <= 5
                        ? OmegaPalette.error
                        : OmegaPalette.primary,
                    backgroundColor: OmegaPalette.border,
                  ),
                ),
                Text('$timeLeft',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (q.imagePath.isNotEmpty) ...[
          QuestionImage(path: q.imagePath, height: 180),
          const SizedBox(height: 14),
        ],
        Text(
          text,
          textAlign: TextAlign.center,
          style: q.type == 'compare' || q.type == 'logic'
              ? Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)
              : Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.4,
          children: [
            for (var i = 0; i < options.length; i++)
              _OptButton(
                label: options[i],
                small: q.type == 'logic',
                state: picked == null
                    ? _Opt.idle
                    : i == answerIdx
                        ? (picked == i ? _Opt.correct : _Opt.revealed)
                        : picked == i
                            ? _Opt.wrong
                            : _Opt.idle,
                onTap: () => _pick(i, answerIdx),
              ),
          ],
        ),
      ],
    );
  }
}

enum _Opt { idle, correct, wrong, revealed }

class _OptButton extends StatelessWidget {
  const _OptButton(
      {required this.label,
      required this.state,
      required this.onTap,
      this.small = false});
  final String label;
  final _Opt state;
  final VoidCallback onTap;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (state) {
      _Opt.correct => (
          OmegaPalette.success.withValues(alpha: 0.14),
          OmegaPalette.success,
          OmegaPalette.success
        ),
      _Opt.wrong => (
          OmegaPalette.error.withValues(alpha: 0.14),
          OmegaPalette.error,
          OmegaPalette.error
        ),
      _Opt.revealed => (
          OmegaPalette.success.withValues(alpha: 0.08),
          OmegaPalette.success,
          OmegaPalette.success
        ),
      _Opt.idle => (OmegaPalette.card, OmegaPalette.border, OmegaPalette.navy),
    };
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border, width: 1.6),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: small ? 15 : null,
                  color: fg)),
        ),
      ),
    );
  }
}
