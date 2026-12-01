import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/omega_scaffold.dart';
import '../../../core/widgets/step_progress.dart';
import '../../../core/widgets/top_bar.dart';
import '../../profile/data/profile_controller.dart';
import 'widgets/setup_widgets.dart';

/// Port of profile-setup.html (self flow, step 2 of 3).
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  int _age = 24;
  final Set<String> _days = {};
  int? _minutes;
  bool _busy = false;

  bool get _complete => _days.isNotEmpty && _minutes != null;

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await ref.read(profileProvider.notifier).completeSelfProfile(
            age: _age,
            days: dayKeys.where(_days.contains).toList(),
            minutes: _minutes!,
          );
      if (mounted) context.go(Routes.home);
    } catch (e) {
      // Profile sync failures no longer block onboarding; in debug the real
      // message is shown so a backend problem stays visible.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  kDebugMode ? '$e' : AppLocalizations.of(context).genericError)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return OmegaScaffold(
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
        child: GradientButton(
          label: l.continueLabel,
          loading: _busy,
          onPressed: _complete ? _save : null,
        ),
      ),
      body: Column(
        children: [
          OmegaTopBar(onBack: () => context.go(Routes.accountType)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const StepProgress(step: 2),
                  const SizedBox(height: 24),
                  Text(l.psHeading,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 6),
                  Text(l.psSub,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: OmegaPalette.slate)),
                  const SizedBox(height: 24),
                  SetupSectionTitle(l.psTitleAge),
                  AgeStepper(
                    value: _age,
                    min: 6,
                    max: 120,
                    onChanged: (v) => setState(() => _age = v),
                  ),
                  const SizedBox(height: 22),
                  SetupSectionTitle(l.titleDays),
                  DayChips(
                    selected: _days,
                    onToggle: (d) => setState(
                        () => _days.contains(d) ? _days.remove(d) : _days.add(d)),
                  ),
                  const SizedBox(height: 22),
                  SetupSectionTitle(l.titleHours),
                  HoursGrid(
                    value: _minutes,
                    onChanged: (m) => setState(() => _minutes = m),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: OmegaPalette.primary.withValues(alpha: 0.05),
                      borderRadius: context.tokens.rMd,
                      border: Border.all(
                          color: OmegaPalette.primary.withValues(alpha: 0.12)),
                    ),
                    child: Text(l.psInfo,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(height: 1.55)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
