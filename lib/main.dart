import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/state/prefs.dart';
import 'core/widgets/splash_screen.dart';

/// The splash stays on screen at least this long, so it does not flash by on
/// a fast start.
const _minSplash = Duration(milliseconds: 1800);

/// Supabase and preferences: the slow part of start-up, run behind the splash.
Future<SharedPreferences> _initialise() async {
  if (Env.hasSupabase) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabaseAnonKey,
    );
  } else {
    debugPrint(
      'Omega: SUPABASE_URL / SUPABASE_ANON_KEY not set, running in local mode '
      '(no backend, auth simulated).',
    );
  }
  return SharedPreferences.getInstance();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('Omega: main at ${DateTime.now().toIso8601String()}');
  // The splash follows the saved Auto/Light/Dark choice, so read that one
  // local value first (a few ms; the instance is cached for later).
  final savedTheme =
      (await SharedPreferences.getInstance()).getString('omega_theme_mode') ??
          'system';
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

  final prefs = await init;
  final left = _minSplash - shown.elapsed;
  if (left > Duration.zero) await Future<void>.delayed(left);
  debugPrint('Omega: starting app at ${DateTime.now().toIso8601String()}');
  runApp(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const OmegaApp(),
    ),
  );
}
