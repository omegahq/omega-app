import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/state/prefs.dart';
import '../../../ai_analysis/data/sleep_stress_controller.dart';
import '../../../settings/presentation/widgets/settings_bits.dart'
    show OmegaDialog;

/// Invisible home-screen widget: once per calendar day, asks whether the
/// user wants to take the sleep & stress survey. The day is stored the
/// moment the dialog is shown, so a dismiss still counts as asked. The
/// prompt fires when HomeScreen is created (app start or a fresh build of
/// the tab); an app left open overnight asks on the next rebuild.
class SleepStressPrompt extends ConsumerStatefulWidget {
  const SleepStressPrompt({super.key});
  @override
  ConsumerState<SleepStressPrompt> createState() => _State();
}

class _State extends ConsumerState<SleepStressPrompt> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAsk());
  }

  Future<void> _maybeAsk() async {
    final prefs = ref.read(sharedPrefsProvider);
    final now = DateTime.now();
    if (!SleepStressPromptGate.due(prefs, now) || !mounted) return;
    await SleepStressPromptGate.markShown(prefs, now);
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => OmegaDialog(
        title: l.ssPromptTitle,
        text: l.ssPromptBody,
        confirmLabel: l.ssPromptConfirm,
        onConfirm: () => Navigator.of(ctx).pop(true),
      ),
    );
    if (yes == true && mounted) context.push(Routes.sleepStress);
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
