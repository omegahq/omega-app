import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/platform/system_ui.dart';
import 'package:omega_app/core/state/app_settings.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Demo mode is what the landing-page screenshots are taken in, so it has to
/// take the status and navigation bars away and put them back: on Android
/// through the MainActivity channel, everywhere else through Flutter.
Future<ProviderContainer> _boot(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({
    'omega_lang': 'en',
    'omega_local_signed_in': true,
    'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_profile_v1': '{"account_type":"myself","user_name":"L",'
        '"onboarding_complete":true,"role":"admin"}',
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const OmegaApp(),
  ));
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
}

void main() {
  testWidgets('the Android channel hides the bars and shows them again',
      (tester) async {
    final native = <String>[];
    final flutter = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('omega/system_ui'), (call) async {
      native.add(call.method);
      return true;
    });
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setEnabledSystemUIMode' ||
          call.method == 'SystemChrome.setEnabledSystemUIOverlays') {
        flutter.add(call.method);
      }
      return null;
    });
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('omega/system_ui'), null);
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    final c = await _boot(tester);
    // Nothing is touched while demo mode is off.
    expect(native, isEmpty);
    expect(flutter, isEmpty);

    c.read(appSettingsProvider.notifier).setDemoMode(true);
    await tester.pumpAndSettle();
    expect(native, ['hide']);
    // The channel answered, so Flutter's own call is not used on Android.
    expect(flutter, isEmpty);

    c.read(appSettingsProvider.notifier).setDemoMode(false);
    await tester.pumpAndSettle();
    expect(native, ['hide', 'show']);
    expect(flutter, isEmpty);
  });

  test('without the channel hide and show fall back to Flutter', () async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    final flutter = <String>[];
    binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setEnabledSystemUIMode') {
        flutter.add('${call.arguments}');
      } else if (call.method == 'SystemChrome.setEnabledSystemUIOverlays') {
        flutter.add('overlays: ${call.arguments}');
      }
      return null;
    });
    addTearDown(() => binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    await hideSystemBars();
    expect(flutter.last, contains('immersiveSticky'));

    await showSystemBars();
    // Restoring asks for both bars back.
    expect(flutter.last, contains('SystemUiOverlay.top'));
    expect(flutter.last, contains('SystemUiOverlay.bottom'));
  });
}
