import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../onboarding/presentation/widgets/setup_widgets.dart';
import '../../../profile/data/profile_controller.dart';

/// Edits the active person's training days and daily minutes (the same two
/// pickers as onboarding and Add Person). The Schedule, Home and Progress
/// screens read these from the profile, so they follow right away.
Future<void> showWeeklyPlanSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: OmegaPalette.bg,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => const _WeeklyPlanSheet(),
  );
}

class _WeeklyPlanSheet extends ConsumerStatefulWidget {
  const _WeeklyPlanSheet();
  @override
  ConsumerState<_WeeklyPlanSheet> createState() => _State();
}

class _State extends ConsumerState<_WeeklyPlanSheet> {
  late final Set<String> _days;
  int? _minutes;
  bool _submitted = false, _saving = false;

  @override
  void initState() {
    super.initState();
    final p = ref.read(profileProvider);
    _days = {...p.activeDays};
    _minutes = p.activeDailyMinutes;
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    if (_days.isEmpty || _minutes == null) return;
    setState(() => _saving = true);
    await ref
        .read(profileProvider.notifier)
        .updatePlan(days: dayKeys.where(_days.contains).toList(), minutes: _minutes!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = ref.watch(profileProvider);
    final person = p.currentPerson;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.92),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                      color: OmegaPalette.border,
                      borderRadius: BorderRadius.circular(99)),
                ),
              ),
              const SizedBox(height: 14),
              Text(l.wpSettingsLabel,
                  key: const Key('wpTitle'),
                  style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: OmegaPalette.navy)),
              if (person != null) ...[
                const SizedBox(height: 4),
                Text(l.wpFor(person.name),
                    style: const TextStyle(
                        fontSize: 12.5, color: OmegaPalette.slate)),
              ],
              const SizedBox(height: 18),
              SetupSectionTitle(l.titleDays),
              DayChips(
                selected: _days,
                onToggle: (d) => setState(
                    () => _days.contains(d) ? _days.remove(d) : _days.add(d)),
              ),
              SetupErrorText(_submitted && _days.isEmpty ? l.errDays : null),
              const SizedBox(height: 18),
              SetupSectionTitle(l.titleHours),
              HoursGrid(
                value: _minutes,
                onChanged: (m) => setState(() => _minutes = m),
              ),
              SetupErrorText(
                  _submitted && _minutes == null ? l.errHours : null),
              const SizedBox(height: 20),
              GradientButton(
                key: const Key('wpSave'),
                label: l.stSave,
                showArrow: false,
                loading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
