import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'prefs.dart';

/// App-level toggles from profile-settings.html's "App Settings" section:
/// voice mode (`omega_voice_mode`), font size (`omega_font_size`), theme mode
/// (`omega_theme_mode`) and the daily notifications toggle
/// (`omega_notifications`).
class AppSettings {
  const AppSettings({
    this.voiceMode = false,
    this.fontSize = 'medium',
    this.notifDaily = true,
    this.soundEnabled = true,
    this.demoMode = false,
    this.themeMode = 'system',
  });

  final bool voiceMode;

  /// 'small' | 'medium' | 'large' (prototype `data-font-size`).
  final String fontSize;
  final bool notifDaily;

  /// Sound effects for assessments and games (Settings > App Settings).
  final bool soundEnabled;

  /// 'system' | 'light' | 'dark'. System follows the platform brightness.
  final String themeMode;

  /// Admin only. The voice companion uses the prototype's static memories
  /// (lib/features/demo) instead of the user's own memory bank.
  final bool demoMode;

  /// Matches the prototype's --fs-base values 12.5 / 14 / 16 against a 14 base.
  double get textScale => switch (fontSize) {
        'small' => 12.5 / 14,
        'large' => 16 / 14,
        _ => 1.0,
      };

  AppSettings copyWith(
          {bool? voiceMode,
          String? fontSize,
          bool? notifDaily,
          bool? soundEnabled,
          bool? demoMode,
          String? themeMode}) =>
      AppSettings(
        voiceMode: voiceMode ?? this.voiceMode,
        fontSize: fontSize ?? this.fontSize,
        notifDaily: notifDaily ?? this.notifDaily,
        soundEnabled: soundEnabled ?? this.soundEnabled,
        demoMode: demoMode ?? this.demoMode,
        themeMode: themeMode ?? this.themeMode,
      );
}

class AppSettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final p = ref.read(sharedPrefsProvider);
    return AppSettings(
      voiceMode: p.getBool('omega_voice_mode') ?? false,
      fontSize: p.getString('omega_font_size') ?? 'medium',
      notifDaily: p.getBool('omega_notif_daily') ?? true,
      soundEnabled: p.getBool('omega_sound_enabled') ?? true,
      demoMode: p.getBool('omega_demo_mode') ?? false,
      themeMode: p.getString('omega_theme_mode') ?? 'system',
    );
  }

  void setVoiceMode(bool v) {
    ref.read(sharedPrefsProvider).setBool('omega_voice_mode', v);
    state = state.copyWith(voiceMode: v);
  }

  void setFontSize(String size) {
    ref.read(sharedPrefsProvider).setString('omega_font_size', size);
    state = state.copyWith(fontSize: size);
  }

  void setSoundEnabled(bool v) {
    ref.read(sharedPrefsProvider).setBool('omega_sound_enabled', v);
    state = state.copyWith(soundEnabled: v);
  }

  void setThemeMode(String mode) {
    ref.read(sharedPrefsProvider).setString('omega_theme_mode', mode);
    state = state.copyWith(themeMode: mode);
  }

  void setDemoMode(bool v) {
    ref.read(sharedPrefsProvider).setBool('omega_demo_mode', v);
    state = state.copyWith(demoMode: v);
  }

  void setNotifDaily(bool v) {
    ref.read(sharedPrefsProvider).setBool('omega_notif_daily', v);
    state = state.copyWith(notifDaily: v);
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
        AppSettingsController.new);
