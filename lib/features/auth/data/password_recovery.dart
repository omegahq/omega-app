import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/state/prefs.dart';
import 'auth_repository.dart';
import 'recovery_link.dart';

/// Whether the app should show the "set a new password" screen.
///
/// A reset link signs the user in, so without this flag the app would treat it
/// as an ordinary sign-in and the password the user came to change would stay
/// as it was.
///
/// Two things raise the flag:
///  * the SDK's PASSWORD_RECOVERY event, which is how a native deep link and a
///    link opened while the app is running arrive;
///  * the start-up check in `main`, for the web page reload, where the SDK
///    exchanges the link inside `Supabase.initialize` before anything in the
///    app is listening and the event has no receiver.
class PasswordRecoveryController extends Notifier<bool> {
  @override
  bool build() {
    final flag = ref.watch(passwordRecoveryFlagProvider);
    void sync() => state = flag.value;
    flag.addListener(sync);
    ref.onDispose(() => flag.removeListener(sync));

    final sub = ref.read(authRepositoryProvider).events.listen((e) {
      if (e == AuthChangeEvent.passwordRecovery) flag.value = true;
      if (e == AuthChangeEvent.signedOut) flag.value = false;
    });
    ref.onDispose(sub.cancel);
    return flag.value;
  }

  /// Leaves the reset screen: the password was saved, or the user backed out.
  ///
  /// The flag is dropped before the storage write finishes, so the router can
  /// move on in the same frame instead of bouncing back here.
  void clear() {
    ref.read(passwordRecoveryFlagProvider).value = false;
    unawaited(ResetPending.clear(ref.read(sharedPrefsProvider)));
  }
}

/// The recovery state itself. A notifier rather than provider state so the
/// start-up check in `main` can raise it before the widget tree exists.
final passwordRecoveryFlagProvider = Provider<ValueNotifier<bool>>((ref) {
  final flag = ValueNotifier<bool>(false);
  ref.onDispose(flag.dispose);
  return flag;
});

final passwordRecoveryProvider =
    NotifierProvider<PasswordRecoveryController, bool>(
        PasswordRecoveryController.new);
