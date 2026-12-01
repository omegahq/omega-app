import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../../../profile/data/profile_controller.dart';
import '../../../profile/domain/models.dart';

// Building blocks shared by the settings and profile screens.

Future<bool?> confirmDialog(BuildContext context,
    {required String title, required String text, required String confirm}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => OmegaDialog(
      danger: true,
      title: title,
      text: text,
      confirmLabel: confirm,
      onConfirm: () => Navigator.of(ctx).pop(true),
    ),
  );
}

/// Shared dialog shell: icon circle, title, text, optional input, actions.
class OmegaDialog extends StatelessWidget {
  const OmegaDialog({
    super.key,
    required this.title,
    required this.text,
    required this.confirmLabel,
    required this.onConfirm,
    this.danger = false,
    this.child,
  });
  final String title, text, confirmLabel;
  final VoidCallback onConfirm;
  final bool danger;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: t.rXl),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: danger
                    ? const LinearGradient(
                        colors: [Color(0xFFEF4444), Color(0xFFF87171)])
                    : t.brandGradient,
              ),
              child: Icon(danger ? Icons.delete_outline : Icons.edit_outlined,
                  color: Colors.white, size: 24),
            ),
            const SizedBox(height: 14),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: OmegaPalette.navy)),
            const SizedBox(height: 8),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13.5, color: OmegaPalette.slate, height: 1.55)),
            if (child != null) ...[const SizedBox(height: 14), child!],
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0x140E9487),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: t.rMd),
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(l.stCancel,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: OmegaPalette.navy)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: danger
                          ? const LinearGradient(
                              colors: [Color(0xFFEF4444), Color(0xFFF87171)])
                          : t.brandGradient,
                      borderRadius: t.rMd,
                    ),
                    child: TextButton(
                      onPressed: onConfirm,
                      child: Text(confirmLabel,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class EditDialog extends StatelessWidget {
  const EditDialog({
    super.key,
    required this.title,
    required this.text,
    required this.controller,
    required this.keyboardType,
    required this.onConfirm,
  });
  final String title, text;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return OmegaDialog(
      title: title,
      text: text,
      confirmLabel: l.stSave,
      onConfirm: onConfirm,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        autofocus: true,
        onSubmitted: (_) => onConfirm(),
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          border: OutlineInputBorder(
              borderRadius: t.rMd,
              borderSide: const BorderSide(color: OmegaPalette.border, width: 1.5)),
          enabledBorder: OutlineInputBorder(
              borderRadius: t.rMd,
              borderSide: const BorderSide(color: OmegaPalette.border, width: 1.5)),
        ),
      ),
    );
  }
}

class SettingsSectionTitle extends StatelessWidget {
  const SettingsSectionTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Padding(
      padding: const EdgeInsets.only(left: 6, right: 6, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 12,
            decoration: BoxDecoration(
                gradient: t.brandGradient,
                borderRadius: BorderRadius.circular(OmegaTokens.radiusPill)),
          ),
          const SizedBox(width: 8),
          Text(isAr ? text : text.toUpperCase(),
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: OmegaPalette.slate,
                  letterSpacing: 0.6)),
        ],
      ),
    );
  }
}

class SettingsCardGroup extends StatelessWidget {
  const SettingsCardGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: OmegaPalette.border, width: 1.5),
        borderRadius: t.rLg,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.icon,
    required this.iconColors,
    required this.label,
    required this.value,
    this.onTap,
    this.trailing,
  });
  final IconData icon;
  final List<Color> iconColors;
  final String label, value;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: iconColors),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: OmegaPalette.navy)),
                  Text(value,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: OmegaPalette.slate)),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else
              const Icon(Icons.chevron_right,
                  size: 16, color: OmegaPalette.slate),
          ],
        ),
      ),
    );
  }
}

class PersonRow extends ConsumerWidget {
  const PersonRow({super.key, required this.person});
  final CarePerson person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final meta = [
      '${person.age} ${l.years}',
      person.relation,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [
                Color(0xFF8B5CF6),
                Color(0xFF3B82F6),
                Color(0xFF0E9487),
              ]),
            ),
            alignment: Alignment.center,
            child: Text(
              (person.name.isEmpty ? '?' : person.name[0]).toUpperCase(),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(person.name.isEmpty ? '—' : person.name,
                    style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: OmegaPalette.navy)),
                Text(meta,
                    style: const TextStyle(
                        fontSize: 12.5, color: OmegaPalette.slate)),
              ],
            ),
          ),
          RoundAction(
            icon: Icons.edit_outlined,
            color: OmegaPalette.primary,
            onTap: () =>
                context.push(Routes.editPerson, extra: person),
          ),
          const SizedBox(width: 8),
          RoundAction(
            icon: Icons.delete_outline,
            color: const Color(0xFFEF4444),
            onTap: () async {
              final ok = await confirmDialog(context,
                  title: l.stConfirmDeletePersonTitle,
                  text: l.stConfirmDeletePersonText,
                  confirm: l.stConfirmDeletePersonConfirm);
              if (ok == true && context.mounted) {
                await ref
                    .read(profileProvider.notifier)
                    .removeCarePerson(person.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l.stPersonDeleted)));
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

class RoundAction extends StatelessWidget {
  const RoundAction(
      {super.key, required this.icon, required this.color, required this.onTap});
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.08),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

class SettingsBackButton extends StatelessWidget {
  const SettingsBackButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.7),
          border: Border.all(color: OmegaPalette.primary.withValues(alpha: 0.15)),
        ),
        child: const Icon(Icons.arrow_back, size: 18, color: OmegaPalette.navy),
      ),
    );
  }
}

class SettingsPills extends StatelessWidget {
  const SettingsPills({
    super.key,
    required this.options,
    required this.selected,
    required this.onPick,
    this.fontSizes,
  });
  final List<(String, String)> options;
  final String selected;
  final ValueChanged<String> onPick;
  final List<double>? fontSizes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: OmegaPalette.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < options.length; i++)
            GestureDetector(
              onTap: () => onPick(options[i].$1),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: options[i].$1 == selected ? Colors.white : null,
                  borderRadius:
                      BorderRadius.circular(OmegaTokens.radiusPill),
                  boxShadow: options[i].$1 == selected
                      ? [
                          BoxShadow(
                              color: OmegaPalette.navy.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2))
                        ]
                      : null,
                ),
                child: Text(options[i].$2,
                    style: TextStyle(
                        fontSize: fontSizes?[i] ?? 12.5,
                        fontWeight: FontWeight.w700,
                        color: options[i].$1 == selected
                            ? OmegaPalette.primary
                            : OmegaPalette.slate)),
              ),
            ),
        ],
      ),
    );
  }
}

class SettingsToggle extends StatelessWidget {
  const SettingsToggle({super.key, required this.on, required this.onChanged});
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      onTap: () => onChanged(!on),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 26,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          gradient: on ? t.brandGradient : null,
          color: on ? null : OmegaPalette.primary.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(OmegaTokens.radiusPill),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment:
              on ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
                shape: BoxShape.circle, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
