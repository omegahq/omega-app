import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/omega_scaffold.dart';
import '../../settings/presentation/widgets/settings_bits.dart'
    show SettingsBackButton;
import '../data/sleep_stress_controller.dart';
import 'widgets/sleep_stress_parts.dart';

/// Sleep & stress survey and result. The prototype has no such screen; the
/// layout follows the app's own cards and tokens. The service returns its
/// generated text in English, shown as-is in every locale.
///
/// The same questions and result are shown inside the daily check-in sheet
/// (see daily_checkin_sheet.dart); the pieces live in sleep_stress_parts.dart.
class SleepStressScreen extends ConsumerStatefulWidget {
  const SleepStressScreen({super.key});
  @override
  ConsumerState<SleepStressScreen> createState() => _State();
}

class _State extends ConsumerState<SleepStressScreen> {
  final _answers = SleepStressAnswers();
  bool _showResult = false;

  void _submit() =>
      ref.read(sleepStressProvider.notifier).submit(_answers.toSurvey());

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // A finished submit with a fresh report flips the screen to the result.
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
    return OmegaScaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(22, 12, 22, 8),
            child: Row(
              children: [
                SettingsBackButton(onTap: () => context.pop()),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(l.ssTitle,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: OmegaPalette.navy)),
                ),
              ],
            ),
          ),
          Expanded(
            child: showResult
                ? SleepStressResultView(report: st.report!)
                : _form(context, l, st),
          ),
        ],
      ),
      bottom: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(22, 8, 22, 20),
        child: showResult
            ? GradientButton(
                label: l.ssDone,
                showArrow: false,
                onPressed: () => context.pop(),
              )
            : GradientButton(
                label: l.ssSubmit,
                loading: st.busy,
                onPressed: st.busy ? null : _submit,
              ),
      ),
    );
  }

  Widget _form(BuildContext context, AppLocalizations l, SleepStressState st) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
      children: [
        Text(l.ssIntro,
            style: const TextStyle(
                fontSize: 13.5, color: OmegaPalette.slate, height: 1.55)),
        const SizedBox(height: 14),
        if (st.failed) ...[
          const SleepStressFailedNotice(),
          const SizedBox(height: 14),
        ],
        SleepStressQuestions(answers: _answers),
        const SizedBox(height: 14),
        Text(l.ssEnglishNote,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: OmegaPalette.slate)),
      ],
    );
  }
}
