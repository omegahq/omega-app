import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../../../profile/data/profile_controller.dart';
import '../../../profile/domain/models.dart';

/// "People I care for" bottom sheet (`#personSwitcherSheet`).
/// Selecting a person flips the whole home view (child <-> memory) because
/// viewModeProvider derives from the selected person's care mode.
void showPersonSwitcher(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _PersonSwitcher(),
  );
}

class _PersonSwitcher extends ConsumerWidget {
  const _PersonSwitcher();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = ref.watch(profileProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: OmegaPalette.border,
                  borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(l.switcherTitle, style: Theme.of(context).textTheme.titleMedium),
            Text(l.switcherSub, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 14),
            for (final person in p.persons) _tile(context, ref, p, person, l),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                context.push(Routes.addPerson);
              },
              icon: const Icon(Icons.add),
              label: Text(l.addPersonSheetLabel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, WidgetRef ref, ProfileState p,
      CarePerson person, AppLocalizations l) {
    final active = p.currentPerson?.id == person.id;
    final memory = person.careMode == CareMode.memory;
    final g = OmegaTokens.of(memory ? ViewMode.memory : ViewMode.child).accentGradient;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          ref.read(profileProvider.notifier).selectPerson(person.id);
          Navigator.of(context).pop();
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? OmegaPalette.primary : OmegaPalette.border,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(gradient: g, shape: BoxShape.circle),
                child: Text(person.name.characters.first.toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(person.name,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                    Text(
                      '${person.age} ${l.years} · ${memory ? l.goalMemoryName : l.goalFullName}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (active)
                const Icon(Icons.check_circle, color: OmegaPalette.primary),
            ],
          ),
        ),
      ),
    );
  }
}
