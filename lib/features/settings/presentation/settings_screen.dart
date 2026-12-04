
import 'widgets/weekly_plan_sheet.dart';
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
import 'widgets/settings_bits.dart';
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
      backgroundColor: OmegaPalette.bg,
      body: SafeArea(
        child: Column(
          children: [
            // topbar: title only. One of the four bottom-navigation tabs, so
            // no back button; the bar is the way between tabs.
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
              child: Row(
                children: [
                  const SizedBox(width: 38),
                  const Spacer(),
                  Text(l.settingsTitle,
                      style: TextStyle(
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
                  _ProfileCard(profile: profile),
                  const SizedBox(height: 22),
                  SettingsSectionTitle(l.stSectionApp),
                  SettingsCardGroup(children: [
                    SettingRow(
                      icon: Icons.language,
                      iconColors: const [Color(0xFF3B82F6), Color(0xFF2EC4B6)],
                      label: l.stLabelLanguage,
                      value: locale == 'en' ? 'English' : 'العربية',
                      trailing: SettingsPills(
                        options: const [('en', 'EN'), ('ar', 'ع')],
                        selected: locale,
                        onPick: (v) =>
                            ref.read(localeProvider.notifier).set(v),
                      ),
                    ),
                    SettingRow(
                      icon: Icons.mic_none,
                      iconColors: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                      label: l.stLabelVoice,
                      value: l.stLabelVoiceValue,
                      trailing: SettingsToggle(
                        on: settings.voiceMode,
                        onChanged: (v) => ref
                            .read(appSettingsProvider.notifier)
                            .setVoiceMode(v),
                      ),
                    ),
                    SettingRow(
                      icon: Icons.text_fields,
                      iconColors: const [Color(0xFF0E9487), Color(0xFF3B82F6)],
                      label: l.stLabelFont,
                      value: l.stLabelFontValue,
                      trailing: SettingsPills(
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
                    SettingRow(
                      icon: Icons.dark_mode_outlined,
                      iconColors: const [Color(0xFF0F8F82), Color(0xFF2F6DBF)],
                      label: l.stLabelTheme,
                      value: switch (settings.themeMode) {
                        'dark' => l.stThemeDark,
                        'light' => l.stThemeLight,
                        _ => l.stThemeSystem,
                      },
                      trailing: SettingsPills(
                        options: [
                          ('system', l.stThemeSystem),
                          ('light', l.stThemeLight),
                          ('dark', l.stThemeDark),
                        ],
                        selected: settings.themeMode,
                        fontSizes: const [11, 11, 11],
                        onPick: (v) => ref
                            .read(appSettingsProvider.notifier)
                            .setThemeMode(v),
                      ),
                    ),
                    SettingRow(
                      icon: Icons.notifications_none,
                      iconColors: const [Color(0xFFF59E0B), Color(0xFFEF4444)],
                      label: l.stLabelNotif,
                      value: l.stLabelNotifValue,
                      trailing: SettingsToggle(
                        on: settings.notifDaily,
                        onChanged: (v) => ref
                            .read(appSettingsProvider.notifier)
                            .setNotifDaily(v),
                      ),
                    ),
                    SettingRow(
                      icon: Icons.volume_up_outlined,
                      iconColors: const [Color(0xFF0E9487), Color(0xFF2EC4B6)],
                      label: l.stLabelSound,
                      value: l.stLabelSoundValue,
                      trailing: SettingsToggle(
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
                    if (_hasPlan(profile))
                      SettingRow(
                        key: const ValueKey('weekly-plan'),
                        icon: Icons.calendar_month_outlined,
                        iconColors: const [Color(0xFF0E9487), Color(0xFF3B82F6)],
                        label: l.wpSettingsLabel,
                        value: l.wpSettingsValue,
                        onTap: () => showWeeklyPlanSheet(context),
                      ),
                    SettingRow(
                      icon: Icons.bedtime_outlined,
                      iconColors: const [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
                      label: l.ssSettingsLabel,
                      value: l.ssSettingsValue,
                      onTap: () => context.push(Routes.sleepStress),
                    ),
                  ]),
                  if (profile.isAdmin) ...[
                    const SizedBox(height: 22),
                    SettingsSectionTitle(l.stSectionAdmin),
                    SettingsCardGroup(children: [
                      SettingRow(
                        key: const ValueKey('admin-question-bank'),
                        icon: Icons.quiz_outlined,
                        iconColors: const [Color(0xFF0E9487), Color(0xFF3B82F6)],
                        label: l.aqSettingsLabel,
                        value: l.aqSettingsValue,
                        onTap: () => context.push(Routes.adminQuestions),
                      ),
                      SettingRow(
                        key: const ValueKey('demo-mode'),
                        icon: Icons.slideshow_outlined,
                        iconColors: const [Color(0xFF3B82F6), Color(0xFF2EC4B6)],
                        label: l.demoModeTitle,
                        value: l.demoModeSub,
                        onTap: () => ref
                            .read(appSettingsProvider.notifier)
                            .setDemoMode(!settings.demoMode),
                        trailing: SettingsToggle(
                          on: settings.demoMode,
                          onChanged: (v) => ref
                              .read(appSettingsProvider.notifier)
                              .setDemoMode(v),
                        ),
                      ),
                    ]),
                  ],
                  const SizedBox(height: 22),
                SettingsSectionTitle(l.stSectionAccount),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0x05EF4444),
                      borderRadius: t.rLg,
                    ),
                    child: SettingsCardGroup(children: [
                      SettingRow(
                        icon: Icons.logout,
                        iconColors: const [Color(0xFFEF4444), Color(0xFFF87171)],
                        label: l.stLabelLogout,
                        value: l.stLabelLogoutValue,
                        onTap: () => _confirmLogout(context, ref),
                      ),
                      SettingRow(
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
  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await confirmDialog(context,
        title: l.stConfirmLogoutTitle,
        text: l.stConfirmLogoutText,
        confirm: l.stConfirmLogoutConfirm);
    if (ok == true) {
      await ref.read(signOutAndResetProvider)();
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await confirmDialog(context,
        title: l.stConfirmDeleteAccountTitle,
        text: l.stConfirmDeleteAccountText,
        confirm: l.stConfirmDeleteAccountConfirm);
    if (ok == true) {
      await ref.read(profileProvider.notifier).deleteAccountData();
    }
  }
}

/// Tap target at the top of Settings that opens the profile screen.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile});
  final ProfileState profile;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return Material(
      color: OmegaPalette.card,
      shape: RoundedRectangleBorder(
        borderRadius: t.rXl,
        side: BorderSide(color: OmegaPalette.border, width: 1.5),
      ),
      child: InkWell(
        borderRadius: t.rXl,
        onTap: () => context.push(Routes.profile),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ProfileAvatar(profile: profile, size: 54),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.userName,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: OmegaPalette.navy)),
                    Text(profile.email.isEmpty ? l.stNotSet : profile.email,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: OmegaPalette.slate)),
                    const SizedBox(height: 2),
                    Text(l.profileCardHint,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: t.accent)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 18, color: OmegaPalette.slate),
            ],
          ),
        ),
      ),
    );
  }
}

/// Memory-mode care people have no training plan, so there is nothing to edit.
bool _hasPlan(ProfileState p) => p.currentPerson?.careMode != CareMode.memory;
