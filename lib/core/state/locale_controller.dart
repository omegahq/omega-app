import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'prefs.dart';

/// Replaces `omega_lang` in localStorage. Arabic is the default.
class LocaleController extends Notifier<Locale> {
  static const _key = 'omega_lang';

  @override
  Locale build() {
    final saved = ref.read(sharedPrefsProvider).getString(_key);
    return Locale(saved == 'en' ? 'en' : 'ar');
  }

  void toggle() => set(state.languageCode == 'ar' ? 'en' : 'ar');

  void set(String code) {
    ref.read(sharedPrefsProvider).setString(_key, code);
    state = Locale(code);
  }
}

final localeProvider =
    NotifierProvider<LocaleController, Locale>(LocaleController.new);
