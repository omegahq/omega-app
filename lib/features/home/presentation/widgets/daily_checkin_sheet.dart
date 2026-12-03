import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../ai_analysis/data/sleep_stress_controller.dart';
import '../../../ai_analysis/presentation/widgets/sleep_stress_parts.dart';
import '../../../profile/data/profile_controller.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../demo/data/demo_mode.dart';
import '../../data/daily_checkin.dart';

/// Invisible home widget: once per calendar day and person, opens the
/// "How are you doing today?" sheet (prototype shouldShowCheckin, 1.2 s
/// after load). The sleep & stress check follows inside the same sheet, on
/// Continue, so nothing is ever stacked on top of it.
class DailyCheckinPrompt extends ConsumerStatefulWidget {
  const DailyCheckinPrompt({super.key});
  @override
  ConsumerState<DailyCheckinPrompt> createState() => _PromptState();
}

class _PromptState extends ConsumerState<DailyCheckinPrompt> {
  int _tries = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1200), _maybeAsk);
  }

  Future<void> _maybeAsk() async {
    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      if (++_tries < 20) _timer = Timer(const Duration(seconds: 2), _maybeAsk);
      return;
    }
    final svc = ref.read(dailyCheckinProvider);
    final person = ref.read(profileProvider).currentPersonId ?? 'me';
    final now = DateTime.now();
    if (!svc.due(person, now)) return;
    await svc.markShown(person, now);
    if (!mounted) return;
    final name = ref.read(profileProvider).currentPerson?.name;
    final child = ref.read(profileProvider).isCaregiver && name != null;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: OmegaPalette.bg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => DailyCheckinSheet(
        name: child ? name : null,
        onSave: (c) => svc.save(person, c),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// The three questions (sleep, stress, energy), each low / mid / high.
/// Continue saves the answers and, once a day, swaps the sheet over to the
/// sleep & stress check. Skip or the close button closes everything and
/// saves nothing.
class DailyCheckinSheet extends ConsumerStatefulWidget {
  const DailyCheckinSheet({super.key, this.name, required this.onSave});

  /// Set when a care person is selected: the wording becomes "{name}'s ...".
  final String? name;
  final void Function(DailyContext) onSave;

  @override
  ConsumerState<DailyCheckinSheet> createState() => _SheetState();
}

class _SheetState extends ConsumerState<DailyCheckinSheet> {
  DailyContext _ctx = const DailyContext();
  final _sleepAnswers = SleepStressAnswers();
  bool _sleepStep = false;

  /// Continue: save the answers, then either swap to the sleep check in this
  /// same sheet (once a day, and only if it has not been done today) or close.
  Future<void> _continue() async {
    if (!_ctx.isEmpty) widget.onSave(_ctx);
    final prefs = ref.read(dataPrefsProvider);
    final now = DateTime.now();
    if (SleepStressPromptGate.due(prefs, now)) {
      // Marked now, so a closed sheet still counts as asked today.
      await SleepStressPromptGate.markShown(prefs, now);
      if (!mounted) return;
      setState(() => _sleepStep = true);
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_sleepStep) {
      return _SleepStep(
        answers: _sleepAnswers,
        onClose: () => Navigator.of(context).pop(),
      );
    }
    final n = widget.name;
    final t = context.tokens;
    final qs = [
      (
        key: 'sleep',
        icon: Icons.nightlight_outlined,
        title: n == null ? l.ciSleep : l.ciSleepChild(n),
        sub: n == null ? l.ciSleepSub : l.ciSleepSubChild(n),
        labels: [l.ciSleepLow, l.ciSleepMid, l.ciSleepHigh],
        value: _ctx.sleep,
      ),
      (
        key: 'stress',
        icon: Icons.show_chart_rounded,
        title: n == null ? l.ciStress : l.ciStressChild(n),
        sub: n == null ? l.ciStressSub : l.ciStressSubChild(n),
        labels: [l.ciLow, l.ciMid, l.ciHigh],
        value: _ctx.stress,
      ),
      (
        key: 'energy',
        icon: Icons.bolt_rounded,
        title: n == null ? l.ciEnergy : l.ciEnergyChild(n),
        sub: n == null ? l.ciEnergySub : l.ciEnergySubChild(n),
        labels: [l.ciLow, l.ciMid, l.ciHigh],
        value: _ctx.energy,
      ),
    ];
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.92),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              decoration: BoxDecoration(
                  color: OmegaPalette.border,
                  borderRadius: BorderRadius.circular(99)),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(22, 6, 22, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(n == null ? l.ciTitle : l.ciTitleChild(n),
                            key: const Key('ciTitle'),
                            style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: OmegaPalette.navy,
                                height: 1.25)),
                        const SizedBox(height: 6),
                        Text(n == null ? l.ciSub : l.ciSubChild(n),
                            style: const TextStyle(
                                fontSize: 12,
                                color: OmegaPalette.slate,
                                height: 1.5)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                              color: OmegaPalette.purple.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(99)),
                          child: Text(l.ciOptional,
                              style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: OmegaPalette.purple)),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    key: const Key('ciClose'),
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: OmegaPalette.primary.withValues(alpha: 0.08)),
                      child: const Icon(Icons.close,
                          size: 15, color: OmegaPalette.slate),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
                children: [
                  for (final q in qs) ...[
                    _Question(
                      qkey: q.key,
                      icon: q.icon,
                      title: q.title,
                      sub: q.sub,
                      labels: q.labels,
                      value: q.value,
                      onPick: (v) => setState(() {
                        _ctx = switch (q.key) {
                          'sleep' => _ctx.copy(sleep: v),
                          'stress' => _ctx.copy(stress: v),
                          _ => _ctx.copy(energy: v),
                        };
                      }),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 14),
              decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Color(0x80E2E8F0)))),
              child: Column(
                children: [
                  GestureDetector(
                    key: const Key('ciContinue'),
                    onTap: _continue,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                          gradient: t.brandGradient, borderRadius: t.rMd),
                      alignment: Alignment.center,
                      child: Text(l.ciContinue,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    key: const Key('ciSkip'),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l.ciSkip,
                        style: const TextStyle(
                            fontSize: 12.5, color: OmegaPalette.slate)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({
    required this.qkey,
    required this.icon,
    required this.title,
    required this.sub,
    required this.labels,
    required this.value,
    required this.onPick,
  });
  final String qkey, title, sub;
  final IconData icon;
  final List<String> labels;
  final CheckinLevel? value;
  final void Function(CheckinLevel) onPick;

  static Color _tone(CheckinLevel v) => switch (v) {
        CheckinLevel.low => OmegaPalette.error,
        CheckinLevel.mid => OmegaPalette.warning,
        CheckinLevel.high => OmegaPalette.success,
      };

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: t.rLg,
        border: Border.all(
            color: value == null
                ? OmegaPalette.border
                : OmegaPalette.purple.withValues(alpha: 0.3),
            width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: OmegaPalette.purple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 17, color: OmegaPalette.purple),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: OmegaPalette.navy)),
                  Text(sub,
                      style: const TextStyle(
                          fontSize: 11, color: OmegaPalette.slate, height: 1.4)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            for (final v in CheckinLevel.values) ...[
              if (v != CheckinLevel.low) const SizedBox(width: 6),
              Expanded(
                child: GestureDetector(
                  key: Key('ci_${qkey}_${v.name}'),
                  onTap: () => onPick(v),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: value == v
                          ? _tone(v).withValues(alpha: 0.12)
                          : Colors.white,
                      borderRadius: t.rMd,
                      border: Border.all(
                          color: value == v
                              ? _tone(v).withValues(alpha: 0.4)
                              : OmegaPalette.border,
                          width: 1.5),
                    ),
                    child: Column(children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: value == v ? _tone(v) : OmegaPalette.border),
                      ),
                      const SizedBox(height: 5),
                      Text(labels[v.index],
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color:
                                  value == v ? _tone(v) : OmegaPalette.navy)),
                    ]),
                  ),
                ),
              ),
            ],
          ]),
        ],
      ),
    );
  }
}

/// Step two of the same sheet: the sleep & stress check, the same questions
/// and report as the standalone screen (sleep_stress_parts.dart).
class _SleepStep extends ConsumerStatefulWidget {
  const _SleepStep({required this.answers, required this.onClose});
  final SleepStressAnswers answers;
  final VoidCallback onClose;

  @override
  ConsumerState<_SleepStep> createState() => _SleepStepState();
}

class _SleepStepState extends ConsumerState<_SleepStep> {
  bool _showResult = false;

  void _submit() =>
      ref.read(sleepStressProvider.notifier).submit(widget.answers.toSurvey());

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    ref.listen(sleepStressProvider, (prev, next) {
      if (prev?.busy == true &&
          !next.busy &&
          !next.failed &&
          next.report != null) {
        setState(() => _showResult = true);
      }
    });
    final st = ref.watch(sleepStressProvider);
    final showResult = _showResult && st.report != null;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.92),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              decoration: BoxDecoration(
                  color: OmegaPalette.border,
                  borderRadius: BorderRadius.circular(99)),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(22, 6, 22, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(l.ssTitle,
                        key: const Key('ssTitle'),
                        style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: OmegaPalette.navy,
                            height: 1.25)),
                  ),
                  InkWell(
                    key: const Key('ssClose'),
                    customBorder: const CircleBorder(),
                    onTap: widget.onClose,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: OmegaPalette.primary.withValues(alpha: 0.08)),
                      child: const Icon(Icons.close,
                          size: 15, color: OmegaPalette.slate),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: showResult
                  ? SleepStressResultView(report: st.report!)
                  : ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
                      children: [
                        Text(l.ssIntro,
                            style: const TextStyle(
                                fontSize: 13,
                                color: OmegaPalette.slate,
                                height: 1.5)),
                        const SizedBox(height: 14),
                        if (st.failed) ...[
                          const SleepStressFailedNotice(),
                          const SizedBox(height: 14),
                        ],
                        SleepStressQuestions(answers: widget.answers),
                        const SizedBox(height: 14),
                        Text(l.ssEnglishNote,
                            style: const TextStyle(
                                fontSize: 11.5, color: OmegaPalette.slate)),
                      ],
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 14),
              decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Color(0x80E2E8F0)))),
              child: showResult
                  ? GestureDetector(
                      key: const Key('ssDone'),
                      onTap: widget.onClose,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        decoration: BoxDecoration(
                            gradient: t.brandGradient, borderRadius: t.rMd),
                        alignment: Alignment.center,
                        child: Text(l.ssDone,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600)),
                      ),
                    )
                  : GradientButton(
                      label: l.ssSubmit,
                      loading: st.busy,
                      onPressed: st.busy ? null : _submit,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
