import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/audio/sound.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/app_settings.dart';
import '../../../core/state/locale_controller.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../profile/data/profile_controller.dart';
import '../../profile/domain/models.dart';

/// Port of profile-settings.html: admin header, admin profile rows,
/// "People I Care For" (caregiver), app settings (language, voice, font,
/// notifications) and the account danger zone.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final profile = ref.watch(profileProvider);
    final settings = ref.watch(appSettingsProvider);
    final locale = ref.watch(localeProvider).languageCode;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // topbar: back + title
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
              child: Row(
                children: [
                  _BackBtn(onTap: () => context.pop()),
                  const Spacer(),
                  Text(l.settingsTitle,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: OmegaPalette.navy)),
                  const Spacer(),
                  const SizedBox(width: 38),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 40),
                children: [
                  _AdminHeader(profile: profile),
                  const SizedBox(height: 22),
                  _SectionTitle(l.stSectionAdmin),
                  _CardGroup(children: [
                    _SettingRow(
                      icon: Icons.person_outline,
                      iconColors: const [Color(0xFF0E9487), Color(0xFF2EC4B6)],
                      label: l.stLabelName,
                      value: profile.userName,
                      onTap: () => _editField(context, ref, _Field.name),
                    ),
                    _SettingRow(
                      icon: Icons.mail_outline,
                      iconColors: const [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                      label: l.labelEmail,
                      value: profile.email.isEmpty ? l.stNotSet : profile.email,
                      onTap: () => _editField(context, ref, _Field.email),
                    ),
                    _SettingRow(
                      icon: Icons.cake_outlined,
                      iconColors: const [Color(0xFFFBBF24), Color(0xFFF59E0B)],
                      label: l.stLabelAge,
                      value: profile.age != null
                          ? '${profile.age} ${l.years}'
                          : l.stNotSet,
                      onTap: () => _editField(context, ref, _Field.age),
                    ),
                  ]),
                  if (profile.isCaregiver) ...[
                    const SizedBox(height: 22),
                    _SectionTitle(l.stSectionPeople),
                    _CardGroup(children: [
                      if (profile.persons.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              const Text('👥',
                                  style: TextStyle(fontSize: 26)),
                              const SizedBox(height: 8),
                              Text('${l.stNoPeople}\n${l.stNoPeopleHint}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: OmegaPalette.slate,
                                      height: 1.5)),
                            ],
                          ),
                        )
                      else
                        for (final p in profile.persons)
                          _PersonRow(person: p),
                      InkWell(
                        onTap: () => context.push(Routes.addPerson),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: const BoxDecoration(
                            color: Color(0x088B5CF6),
                            border: Border(
                                top: BorderSide(color: OmegaPalette.border)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add,
                                  size: 18, color: OmegaPalette.purple),
                              const SizedBox(width: 8),
                              Text(l.stAddPersonBtn,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: OmegaPalette.purple)),
                            ],
                          ),
                        ),
                      ),
                    ]),
                  ],
                  const SizedBox(height: 22),
                  _SectionTitle(l.stSectionApp),
                  _CardGroup(children: [
                    _SettingRow(
                      icon: Icons.language,
                      iconColors: const [Color(0xFF3B82F6), Color(0xFF2EC4B6)],
                      label: l.stLabelLanguage,
                      value: locale == 'en' ? 'English' : 'العربية',
                      trailing: _Pills(
                        options: const [('en', 'EN'), ('ar', 'ع')],
                        selected: locale,
                        onPick: (v) =>
                            ref.read(localeProvider.notifier).set(v),
                      ),
                    ),
                    _SettingRow(
                      icon: Icons.mic_none,
                      iconColors: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                      label: l.stLabelVoice,
                      value: l.stLabelVoiceValue,
                      trailing: _Toggle(
                        on: settings.voiceMode,
                        onChanged: (v) => ref
                            .read(appSettingsProvider.notifier)
                            .setVoiceMode(v),
                      ),
                    ),
                    _SettingRow(
                      icon: Icons.text_fields,
                      iconColors: const [Color(0xFF0E9487), Color(0xFF3B82F6)],
                      label: l.stLabelFont,
                      value: l.stLabelFontValue,
                      trailing: _Pills(
                        options: const [
                          ('small', 'A'),
                          ('medium', 'A'),
                          ('large', 'A')
                        ],
                        selected: settings.fontSize,
                        fontSizes: const [11, 14, 17],
                        onPick: (v) => ref
                            .read(appSettingsProvider.notifier)
                            .setFontSize(v),
                      ),
                    ),
                    _SettingRow(
                      icon: Icons.notifications_none,
                      iconColors: const [Color(0xFFF59E0B), Color(0xFFEF4444)],
                      label: l.stLabelNotif,
                      value: l.stLabelNotifValue,
                      trailing: _Toggle(
                        on: settings.notifDaily,
                        onChanged: (v) => ref
                            .read(appSettingsProvider.notifier)
                            .setNotifDaily(v),
                      ),
                    ),
                    _SettingRow(
                      icon: Icons.volume_up_outlined,
                      iconColors: const [Color(0xFF0E9487), Color(0xFF2EC4B6)],
                      label: l.stLabelSound,
                      value: l.stLabelSoundValue,
                      trailing: _Toggle(
                        on: settings.soundEnabled,
                        onChanged: (v) {
                          ref
                              .read(appSettingsProvider.notifier)
                              .setSoundEnabled(v);
                          // Switching it on previews the sound, so a silent
                          // device is obvious right here.
                          if (v) {
                            ref.read(soundServiceProvider).play(SoundId.correct);
                          }
                        },
                      ),
                    ),
                  ]),
                  const SizedBox(height: 22),
                if (profile.isAdmin) ...[
                  _SectionTitle(l.aqSettingsLabel),
                  _CardGroup(children: [
                    _SettingRow(
                      icon: Icons.quiz_outlined,
                      iconColors: const [
                        Color(0xFF8B5CF6),
                        Color(0xFF6366F1)
                      ],
                      label: l.aqSettingsLabel,
                      value: l.aqSettingsValue,
                      onTap: () => context.push(Routes.adminQuestions),
                    ),
                  ]),
                  const SizedBox(height: 22),
                ],
                _SectionTitle(l.stSectionAccount),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0x05EF4444),
                      borderRadius: t.rLg,
                    ),
                    child: _CardGroup(children: [
                      _SettingRow(
                        icon: Icons.logout,
                        iconColors: const [Color(0xFFEF4444), Color(0xFFF87171)],
                        label: l.stLabelLogout,
                        value: l.stLabelLogoutValue,
                        onTap: () => _confirmLogout(context, ref),
                      ),
                      _SettingRow(
                        icon: Icons.delete_outline,
                        iconColors: const [Color(0xFFEF4444), Color(0xFFF87171)],
                        label: l.stLabelDelete,
                        value: l.stLabelDeleteValue,
                        onTap: () => _confirmDeleteAccount(context, ref),
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editField(BuildContext context, WidgetRef ref, _Field f) async {
    final l = AppLocalizations.of(context);
    final profile = ref.read(profileProvider);
    final (title, text, initial, type) = switch (f) {
      _Field.name => (l.stEditNameTitle, l.stEditNameText, profile.userName,
          TextInputType.text),
      _Field.email => (
          l.stEditEmailTitle,
          l.stEditEmailText,
          profile.email,
          TextInputType.emailAddress
        ),
      _Field.age => (
          l.stEditAgeTitle,
          l.stEditAgeText,
          profile.age?.toString() ?? '',
          TextInputType.number
        ),
    };
    final ctrl = TextEditingController(text: initial);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => _EditDialog(
        title: title,
        text: text,
        controller: ctrl,
        keyboardType: type,
        onConfirm: () {
          final v = ctrl.text.trim();
          final messenger = ScaffoldMessenger.of(ctx);
          final ll = AppLocalizations.of(ctx);
          switch (f) {
            case _Field.name:
              if (v.length < 2) return;
              ref.read(profileProvider.notifier).updateAdmin(name: v);
            case _Field.email:
              if (v.isNotEmpty &&
                  !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)) {
                messenger.showSnackBar(SnackBar(content: Text(ll.stInvalidEmail)));
                return;
              }
              ref.read(profileProvider.notifier).updateAdmin(email: v);
            case _Field.age:
              final n = int.tryParse(v);
              if (n == null || n < 6 || n > 120) {
                messenger.showSnackBar(SnackBar(content: Text(ll.stInvalidAge)));
                return;
              }
              ref.read(profileProvider.notifier).updateAdmin(age: n);
          }
          Navigator.of(ctx).pop(true);
        },
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.stSaved)));
    }
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await _confirmDialog(context,
        title: l.stConfirmLogoutTitle,
        text: l.stConfirmLogoutText,
        confirm: l.stConfirmLogoutConfirm);
    if (ok == true) {
      await ref.read(signOutAndResetProvider)();
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await _confirmDialog(context,
        title: l.stConfirmDeleteAccountTitle,
        text: l.stConfirmDeleteAccountText,
        confirm: l.stConfirmDeleteAccountConfirm);
    if (ok == true) {
      await ref.read(profileProvider.notifier).deleteAccountData();
    }
  }
}

enum _Field { name, email, age }

Future<bool?> _confirmDialog(BuildContext context,
    {required String title, required String text, required String confirm}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => _OmegaDialog(
      danger: true,
      title: title,
      text: text,
      confirmLabel: confirm,
      onConfirm: () => Navigator.of(ctx).pop(true),
    ),
  );
}

/// Shared dialog shell: icon circle, title, text, optional input, actions.
class _OmegaDialog extends StatelessWidget {
  const _OmegaDialog({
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

class _EditDialog extends StatelessWidget {
  const _EditDialog({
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
    return _OmegaDialog(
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

class _AdminHeader extends ConsumerWidget {
  const _AdminHeader({required this.profile});
  final ProfileState profile;

  /// Settings header photo: tap to pick and upload a new profile picture.
  Future<void> _pickPhoto(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1024);
    if (picked == null) return;
    await ref.read(profileProvider.notifier).setAvatar(File(picked.path));
    messenger.showSnackBar(SnackBar(content: Text(l.stPhotoSaved)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: OmegaPalette.border, width: 1.5),
        borderRadius: t.rXl,
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: l.stChangePhoto,
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => _pickPhoto(context, ref),
              child: Stack(clipBehavior: Clip.none, children: [
                ProfileAvatar(profile: profile, size: 62),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: OmegaPalette.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.photo_camera,
                        size: 12, color: Colors.white),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.userName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: OmegaPalette.navy)),
                Text(profile.email.isEmpty ? l.stNotSet : profile.email,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: OmegaPalette.slate)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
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

class _CardGroup extends StatelessWidget {
  const _CardGroup({required this.children});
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

class _SettingRow extends StatelessWidget {
  const _SettingRow({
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

class _PersonRow extends ConsumerWidget {
  const _PersonRow({required this.person});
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
          _RoundAction(
            icon: Icons.edit_outlined,
            color: OmegaPalette.primary,
            onTap: () =>
                context.push(Routes.editPerson, extra: person),
          ),
          const SizedBox(width: 8),
          _RoundAction(
            icon: Icons.delete_outline,
            color: const Color(0xFFEF4444),
            onTap: () async {
              final ok = await _confirmDialog(context,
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

class _RoundAction extends StatelessWidget {
  const _RoundAction(
      {required this.icon, required this.color, required this.onTap});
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

class _BackBtn extends StatelessWidget {
  const _BackBtn({required this.onTap});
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

class _Pills extends StatelessWidget {
  const _Pills({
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

class _Toggle extends StatelessWidget {
  const _Toggle({required this.on, required this.onChanged});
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
