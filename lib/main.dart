import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/state/prefs.dart';
import 'core/widgets/splash_screen.dart';

/// The splash stays at least this long, so it does not flash by on a fast start.
const _minSplash = Duration(milliseconds: 1800);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Draw the splash first, then do the slow start-up work behind it.
  runApp(const OmegaSplash());
  debugPrint(
      'Omega: splash runApp called at ${DateTime.now().toIso8601String()}');
  final clock = Stopwatch()..start();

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

  final prefs = await SharedPreferences.getInstance();
  final left = _minSplash - clock.elapsed;
  if (left > Duration.zero) await Future<void>.delayed(left);
  debugPrint(
      'Omega: init done at ${DateTime.now().toIso8601String()}, starting app');
  runApp(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const OmegaApp(),
    ),
  );
}
