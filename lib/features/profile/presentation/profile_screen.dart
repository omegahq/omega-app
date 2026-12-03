
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../profile/data/profile_controller.dart';
import '../../profile/domain/models.dart';
import '../../settings/presentation/widgets/settings_bits.dart';

/// The account owner's profile: photo, name, email, age, and (caregiver) the
/// people they care for. These rows used to live in Settings.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
              child: Row(
                children: [
                  SettingsBackButton(
                      onTap: () =>
                          context.canPop() ? context.pop() : context.go(Routes.home)),
                  const Spacer(),
                  Text(l.profileTitle,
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
                  ProfileHeader(profile: profile),
                  const SizedBox(height: 22),
                  SettingsSectionTitle(l.stSectionAdmin),
                  SettingsCardGroup(children: [
                    SettingRow(
                      icon: Icons.person_outline,
                      iconColors: const [Color(0xFF0E9487), Color(0xFF2EC4B6)],
                      label: l.stLabelName,
                      value: profile.userName,
                      onTap: () => _editField(context, ref, _Field.name),
                    ),
                    SettingRow(
                      icon: Icons.mail_outline,
                      iconColors: const [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                      label: l.labelEmail,
                      value: profile.email.isEmpty ? l.stNotSet : profile.email,
                      onTap: () => _editField(context, ref, _Field.email),
                    ),
                    SettingRow(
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
                    SettingsSectionTitle(l.stSectionPeople),
                    SettingsCardGroup(children: [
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
                          PersonRow(person: p),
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
      builder: (ctx) => EditDialog(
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
}

enum _Field { name, email, age }

class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({super.key, required this.profile});
  final ProfileState profile;

  /// Settings header photo: tap to pick and upload a new profile picture.
  Future<void> _pickPhoto(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1024);
    if (picked == null) return;
    // Bytes, not a path: the web build has no readable local path.
    final bytes = await picked.readAsBytes();
    await ref.read(profileProvider.notifier)
        .setAvatar(bytes, localPath: picked.path);
    messenger.showSnackBar(SnackBar(content: Text(l.stPhotoSaved)));
  }

  /// Tapping the picture opens a modal with the photo and Change / Remove.
  Future<void> _showPhoto(BuildContext context, WidgetRef ref) async {
    final choice = await showDialog<_PhotoChoice>(
      context: context,
      builder: (_) => const _PhotoDialog(),
    );
    if (!context.mounted) return;
    final l = AppLocalizations.of(context);
    switch (choice) {
      case _PhotoChoice.change:
        await _pickPhoto(context, ref);
      case _PhotoChoice.remove:
        final messenger = ScaffoldMessenger.of(context);
        await ref.read(profileProvider.notifier).removeAvatar();
        messenger.showSnackBar(SnackBar(content: Text(l.profilePhotoRemoved)));
      case null:
        break;
    }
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
              onTap: () => _showPhoto(context, ref),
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

enum _PhotoChoice { change, remove }

/// The photo at full size with two buttons. Remove is disabled while there
/// is no photo to remove.
class _PhotoDialog extends ConsumerWidget {
  const _PhotoDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    final profile = ref.watch(profileProvider);
    final hasPhoto = profile.avatarPath != null || profile.avatarLocalPath != null;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: t.rXl),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProfileAvatar(profile: profile, size: 220),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey('photo-remove'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: OmegaPalette.error,
                      side: BorderSide(
                          color: hasPhoto
                              ? OmegaPalette.error
                              : OmegaPalette.border),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: t.rMd),
                    ),
                    onPressed: hasPhoto
                        ? () => Navigator.of(context).pop(_PhotoChoice.remove)
                        : null,
                    child: Text(l.profilePhotoRemove),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        gradient: t.brandGradient, borderRadius: t.rMd),
                    child: TextButton(
                      key: const ValueKey('photo-change'),
                      style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14)),
                      onPressed: () =>
                          Navigator.of(context).pop(_PhotoChoice.change),
                      child: Text(l.profilePhotoChange,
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
