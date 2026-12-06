import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'prefs.dart';

/// Replaces `omega_lang` in localStorage. English is the default; Arabic is
/// one tap away, through the language button in the top bar or the EN / ع
/// pills in Settings > Language.
class LocaleController extends Notifier<Locale> {
  static const _key = 'omega_lang';

  @override
  Locale build() {
    final saved = ref.read(sharedPrefsProvider).getString(_key);
    return Locale(saved == 'ar' ? 'ar' : 'en');
  }

  void toggle() => set(state.languageCode == 'ar' ? 'en' : 'ar');

  void set(String code) {
    ref.read(sharedPrefsProvider).setString(_key, code);
    state = Locale(code);
  }
}

final localeProvider =
    NotifierProvider<LocaleController, Locale>(LocaleController.new);
