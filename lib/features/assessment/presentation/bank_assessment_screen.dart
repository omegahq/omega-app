import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../exercise/domain/bank_question.dart';
import '../../exercise/presentation/widgets/question_image.dart';
import '../../profile/data/profile_controller.dart';
import '../data/bank_assessment_provider.dart';
import '../domain/bank_round.dart';
import '../domain/response_log.dart';
import 'widgets/assessment_shell.dart';
import 'widgets/game_bits.dart';

/// Opens the bank-driven assessment for a skill. It runs when the bank has at
/// least [bankRoundMin] eligible rows for the person's age group, otherwise
/// [AssessmentUnavailable] explains that and offers a retry.
class AssessmentGate extends ConsumerWidget {
  const AssessmentGate({super.key, required this.skill});
  final String skill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cfg = bankSkills[skill]!;
    final profile = ref.watch(profileProvider);
    final age = profile.isCaregiver ? profile.currentPerson?.age : profile.age;
    final rows = ref.watch(assessmentBankProvider(cfg.kind));
    return rows.when(
      loading: () => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 14),
              Text(AppLocalizations.of(context).baLoading),
            ],
          ),
        ),
      ),
      error: (_, __) => AssessmentUnavailable(kind: cfg.kind),
      data: (list) {
        final eligible = eligibleRows(list, ageGroupFor(age));
        if (eligible.length < bankRoundMin) {
          return AssessmentUnavailable(kind: cfg.kind);
        }
        return BankAssessmentScreen(skill: skill, eligible: eligible);
      },
    );
  }
}

/// One assessment skill played from bank rows: intro, [bankRoundSize]
/// multiple-choice questions, the shared result card.
///
/// What a row can express: text, four options, the answer, a picture, a story,
/// an exposure time (picture and story are hidden after it) and a time limit.
/// Not used: hints (this is a test), points (accuracy is the share correct).
class BankAssessmentScreen extends ConsumerStatefulWidget {
  const BankAssessmentScreen(
      {super.key, required this.skill, required this.eligible});
  final String skill;
  final List<BankQuestion> eligible;

  @override
  ConsumerState<BankAssessmentScreen> createState() => _BankState();
}

enum _Phase { intro, study, ask, reveal, result }

class _BankState extends ConsumerState<BankAssessmentScreen> with AsmTimers {
  late final List<BankQuestion> _round = pickRound(widget.eligible);
  _Phase _phase = _Phase.intro;
  int _i = 0;
  int _correct = 0;
  int _acc = 0;
  int? _picked; // null on a timeout
  bool _timedOut = false;
  double _fraction = 1;
  final _clock = QuestionClock();

  BankSkill get _cfg => bankSkills[widget.skill]!;
  BankQuestion get _q => _round[_i];

  @override
  void initState() {
    super.initState();
    ResponseRecorder.instance.clear(widget.skill);
  }

  void _begin(int i) {
    cancelAll();
    _i = i;
    _picked = null;
    _timedOut = false;
    final study = studySeconds(_q);
    if (study > 0) {
      setState(() {
        _phase = _Phase.study;
        _fraction = 1;
      });
      _countdown(study, onEnd: _ask);
    } else {
      _ask();
    }
  }

  void _ask() {
    cancelAll();
    setState(() {
      _phase = _Phase.ask;
      _fraction = 1;
    });
    _clock.lap();
    final limit = _q.timeLimitSeconds ?? 0;
    if (limit > 0) _countdown(limit, onEnd: () => _answer(null));
  }

  void _countdown(int seconds, {required VoidCallback onEnd}) {
    // Counted in ticks rather than wall time, like the built-in games.
    final total = seconds * 1000;
    var elapsed = 0;
    every(const Duration(milliseconds: 100), (t) {
      elapsed += 100;
      final left = total - elapsed;
      if (left <= 0) {
        t.cancel();
        onEnd();
      } else {
        setState(() => _fraction = left / total);
      }
    });
  }

  void _answer(int? choice) {
    if (_phase != _Phase.ask) return;
    cancelAll();
    final ok = choice != null && choice == _q.answer;
    ResponseRecorder.instance.add(
        widget.skill, _cfg.kind.replaceFirst('assessment-', ''), _clock.lap(), ok);
    if (ok) _correct++;
    setState(() {
      _picked = choice;
      _timedOut = choice == null;
      _phase = _Phase.reveal;
    });
  }

  void _advance() {
    if (_i + 1 < _round.length) {
      _begin(_i + 1);
      return;
    }
    _acc = (_correct / _round.length * 100).round();
    setState(() => _phase = _Phase.result);
    ref.read(profileProvider.notifier).recordSkill(widget.skill, _acc,
        responses: ResponseRecorder.instance.take(widget.skill)).catchError((_) {});
  }

  _Copy _copy(AppLocalizations l) => switch (widget.skill) {
        'memory' => _Copy('\u{1F9E0}', l.memStartTitle, l.memStartDesc,
            l.memTransGreat, l.memTransGreatDesc, l.memTransEncourage, l.memTransEncourageDesc, l.asmNext),
        'attention' => _Copy('\u{1F3AF}', l.attStartTitle, l.attStartDesc,
            l.attTransGreat, l.attTransGreatDesc, l.attTransEncourage, l.attTransEncourageDesc, l.asmNext),
        'problem' => _Copy('\u{1F9E9}', l.probStartTitle, l.probStartDesc,
            l.probTransGreat, l.probTransGreatDesc, l.probTransEncourage, l.probTransEncourageDesc, l.asmNext),
        'visual' => _Copy('\u{1F441}\uFE0F', l.visStartTitle, l.visStartDesc,
            l.visTransGreat, l.visTransGreatDesc, l.visTransEncourage, l.visTransEncourageDesc, l.asmNext),
        _ => _Copy('\u{1F9E0}', l.reaStartTitle, l.reaStartDesc,
            l.reaTransGreat, l.reaTransGreatDesc, l.reaTransEncourage, l.reaTransEncourageDesc, l.reaFinish),
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = _copy(l);
    final ar = Localizations.localeOf(context).languageCode == 'ar';

    if (_phase == _Phase.intro) {
      return AssessmentShell(
        step: 0,
        footer: AsmButton(
            label: l.asmStartChallenge, onPressed: () => _begin(0)),
        body: StartInterstitial(emoji: c.emoji, title: c.title, desc: c.desc),
      );
    }
    if (_phase == _Phase.result) {
      return AssessmentResult(
        accuracy: _acc,
        greatTitle: c.great,
        greatDesc: c.greatDesc,
        encourageTitle: c.encourage,
        encourageDesc: c.encourageDesc,
        buttonLabel: c.button,
        onNext: () => context.go(_cfg.next),
      );
    }

    final q = _q;
    final text = ar && q.textAr.trim().isNotEmpty ? q.textAr : q.text;
    final useAr = ar && q.optionsAr.every((o) => o.trim().isNotEmpty);
    final opts = useAr ? q.optionsAr : q.options;
    final story = ar && q.storyAr.trim().length > 1 ? q.storyAr : q.story;
    final studyText = ar && q.studyTextAr.trim().isNotEmpty
        ? q.studyTextAr
        : q.studyText;
    final studying = _phase == _Phase.study;
    final reveal = _phase == _Phase.reveal;
    final hasTimer = studying || (_phase == _Phase.ask && (q.timeLimitSeconds ?? 0) > 0);
    final explanation =
        ar && q.explanationAr.trim().isNotEmpty ? q.explanationAr : q.explanation;

    return AssessmentShell(
      step: _i * 3 ~/ _round.length,
      centered: false,
      footer: reveal
          ? AsmButton(label: l.baContinue, onPressed: _advance)
          : null,
      body: Column(
        key: ValueKey('bank-q-$_i-${_phase.name}'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasTimer)
            TimerBar(
                fraction: _fraction,
                warning: _fraction < 0.2,
                maxWidth: 420),
          if (studying)
            InstructionBox(l.baMemorize(
                ((_q.exposureSeconds ?? 0) * _fraction).ceil().toString()))
          else
            InstructionBox(text),
          if (q.imagePath.isNotEmpty && (studying || !_hidesStudy(q)))
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: QuestionImage(path: q.imagePath),
            ),
          if (story.trim().isNotEmpty && (studying || !_hidesStudy(q)))
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(story,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 15, color: OmegaPalette.slate, height: 1.5)),
            ),
          // While studying, the question text is hidden: it often describes
          // the items and would give the answer away. Only the optional
          // study text is shown; the question appears when the study hides.
          if (studying && studyText.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(studyText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 13, color: OmegaPalette.slate, height: 1.4)),
            ),
          if (!studying)
            for (var k = 0; k < opts.length; k++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OptionTile(
                  key: ValueKey('bank-opt-$k'),
                  onTap: reveal ? null : () => _answer(k),
                  fill: reveal
                      ? (k == q.answer
                          ? correctFill
                          : (k == _picked ? wrongFill : Colors.white))
                      : Colors.white,
                  border: reveal
                      ? (k == q.answer
                          ? OmegaPalette.success
                          : (k == _picked
                              ? OmegaPalette.error
                              : OmegaPalette.border))
                      : OmegaPalette.border,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                    child: Text(opts[k],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: OmegaPalette.navy)),
                  ),
                ),
              ),
          if (reveal) ...[
            const SizedBox(height: 4),
            Text(
                _timedOut
                    ? l.baTimeUp
                    : (_picked == q.answer ? l.baCorrect : l.baWrong),
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _picked == q.answer
                        ? OmegaPalette.success
                        : OmegaPalette.error)),
            if (explanation.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(explanation,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 13.5, color: OmegaPalette.slate, height: 1.5)),
              ),
          ],
        ],
      ),
    );
  }

  /// After the study window the picture and story are hidden, but only for
  /// questions that had one (studySeconds > 0).
  bool _hidesStudy(BankQuestion q) => studySeconds(q) > 0;
}

class _Copy {
  const _Copy(this.emoji, this.title, this.desc, this.great, this.greatDesc,
      this.encourage, this.encourageDesc, this.button);
  final String emoji, title, desc, great, greatDesc, encourage, encourageDesc, button;
}

/// Shown when the bank has too few questions for this skill and age group.
class AssessmentUnavailable extends ConsumerWidget {
  const AssessmentUnavailable({super.key, required this.kind});
  final String kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return AssessmentShell(
      guardExit: false,
      footer: AsmButton(
          label: l.baRetry,
          onPressed: () => ref.invalidate(assessmentBankProvider(kind))),
      body: StartInterstitial(
          emoji: '\u{1F4ED}', title: l.baUnavailableTitle, desc: l.baUnavailableDesc),
    );
  }
}
