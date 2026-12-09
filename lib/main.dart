import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/state/prefs.dart';
import 'core/widgets/splash_screen.dart';
import 'features/auth/data/password_recovery.dart';
import 'features/auth/data/recovery_link.dart';

/// The splash stays on screen at least this long, so it does not flash by on
/// a fast start.
const _minSplash = Duration(milliseconds: 1800);

/// What start-up learned before the widget tree exists.
class _Startup {
  const _Startup(this.prefs, this.recovery);

  final SharedPreferences prefs;

  /// Raised when this start came from a password reset link, so the router can
  /// open the "set a new password" screen instead of the home tab.
  final ValueNotifier<bool> recovery;
}

/// Supabase and preferences: the slow part of start-up, run behind the splash.
Future<_Startup> _initialise() async {
  final prefs = await SharedPreferences.getInstance();
  final recovery = ValueNotifier<bool>(false);
  if (!Env.hasSupabase) {
    debugPrint(
      'Omega: SUPABASE_URL / SUPABASE_ANON_KEY not set, running in local mode '
      '(no backend, auth simulated).',
    );
    return _Startup(prefs, recovery);
  }

  // Read the address before Supabase.initialize: the SDK exchanges an auth
  // link and clears those parameters while it starts, so afterwards there is
  // nothing left to read.
  final fromLink = kIsWeb && isAuthLink(Uri.base);
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
  );

  final auth = Supabase.instance.client.auth;
  // The web page reload is the case the event below cannot cover: the code
  // exchange runs inside Supabase.initialize, before anything in the app is
  // listening, so the reset requested here recently is what identifies the
  // link. Both the link and the request have to point at the same address.
  if (fromLink) {
    final pending = ResetPending.email(prefs);
    final email = auth.currentUser?.email?.toLowerCase();
    if (pending != null && email != null && pending == email) {
      recovery.value = true;
    }
  }
  // A native recovery link can also arrive before the widget tree exists.
  auth.onAuthStateChange.listen((s) {
    if (s.event == AuthChangeEvent.passwordRecovery) recovery.value = true;
    if (s.event == AuthChangeEvent.signedOut) recovery.value = false;
  });

  return _Startup(prefs, recovery);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('Omega: main at ${DateTime.now().toIso8601String()}');
  // The splash follows the saved Auto/Light/Dark choice, so read that one
  // local value first (a few ms; the instance is cached for later).
  final savedTheme = await savedThemeMode();
  // Draw the splash first, and start the slow work at the same time.
  runApp(OmegaSplash(themeMode: savedTheme));
  final init = _initialise();

  // The minimum splash time counts from the first frame that is really on
  // screen, not from this call. Before, the clock started here, so when the
  // first frame came late (engine start, SVG load) the minimum had already
  // run out, the real app replaced the splash after one frozen frame, and the
  // dots never visibly moved.
  await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
  final shown = Stopwatch()..start();
  debugPrint('Omega: splash on screen at ${DateTime.now().toIso8601String()}');

  final startup = await init;
  final left = _minSplash - shown.elapsed;
  if (left > Duration.zero) await Future<void>.delayed(left);
  debugPrint('Omega: starting app at ${DateTime.now().toIso8601String()}');
  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(startup.prefs),
        passwordRecoveryFlagProvider.overrideWithValue(startup.recovery),
      ],
      child: const OmegaApp(),
    ),
  );
}
