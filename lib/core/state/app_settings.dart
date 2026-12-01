import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'prefs.dart';

/// App-level toggles from profile-settings.html's "App Settings" section:
/// voice mode (`omega_voice_mode`), font size (`omega_font_size`) and the
/// daily notifications toggle (`omega_notifications`).
class AppSettings {
  const AppSettings({
    this.voiceMode = false,
    this.fontSize = 'medium',
    this.notifDaily = true,
  });

  final bool voiceMode;

  /// 'small' | 'medium' | 'large' (prototype `data-font-size`).
  final String fontSize;
  final bool notifDaily;

  /// Matches the prototype's --fs-base values 12.5 / 14 / 16 against a 14 base.
  double get textScale => switch (fontSize) {
        'small' => 12.5 / 14,
        'large' => 16 / 14,
        _ => 1.0,
      };

  AppSettings copyWith({bool? voiceMode, String? fontSize, bool? notifDaily}) =>
      AppSettings(
        voiceMode: voiceMode ?? this.voiceMode,
        fontSize: fontSize ?? this.fontSize,
        notifDaily: notifDaily ?? this.notifDaily,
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

  void setNotifDaily(bool v) {
    ref.read(sharedPrefsProvider).setBool('omega_notif_daily', v);
    state = state.copyWith(notifDaily: v);
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
        AppSettingsController.new);
