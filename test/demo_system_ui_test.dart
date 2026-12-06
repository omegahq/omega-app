import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/state/app_settings.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Demo mode is what he takes the landing-page screenshots in, so it has to
/// take the status and navigation bars away and put them back.
void main() {
  testWidgets('demo mode hides the system bars and restores them',
      (tester) async {
    final modes = <String>[];
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      // Two different platform calls: a named mode for hiding the bars, and
      // the overlay list for putting them back.
      if (call.method == 'SystemChrome.setEnabledSystemUIMode') {
        modes.add('${call.arguments}');
      } else if (call.method == 'SystemChrome.setEnabledSystemUIOverlays') {
        modes.add('overlays: ${call.arguments}');
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    SharedPreferences.setMockInitialValues({
      'omega_lang': 'en',
      'omega_local_signed_in': true,
      'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
      'omega_daily_checkin_date_me':
          SleepStressPromptGate.stamp(DateTime.now()),
      'omega_profile_v1': '{"account_type":"myself","user_name":"L",'
          '"onboarding_complete":true,"role":"admin"}',
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const OmegaApp(),
    ));
    await tester.pumpAndSettle();
    final c = ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
    // Nothing is touched while demo mode is off.
    expect(modes, isEmpty);

    c.read(appSettingsProvider.notifier).setDemoMode(true);
    await tester.pumpAndSettle();
    expect(modes.last, contains('immersiveSticky'));

    c.read(appSettingsProvider.notifier).setDemoMode(false);
    await tester.pumpAndSettle();
    // Restoring asks for both bars back.
    expect(modes.last, contains('SystemUiOverlay.top'));
    expect(modes.last, contains('SystemUiOverlay.bottom'));
  });
}
