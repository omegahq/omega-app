import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/features/home/data/daily_checkin.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _boot(WidgetTester tester, {String? checkinDate}) async {
  tester.view.physicalSize = const Size(1100, 2800);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'omega_lang': 'en',
    'omega_local_signed_in': true,
    'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    if (checkinDate != null) DailyCheckin.dateKey('me'): checkinDate,
    'omega_profile_v1': jsonEncode({
      'account_type': 'myself',
      'user_name': 'Laila',
      'age': 40,
      'onboarding_complete': true,
    }),
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const OmegaApp(),
  ));
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return prefs;
}

void main() {
  testWidgets('the check-in sheet asks sleep, stress and energy and saves',
      (tester) async {
    final prefs = await _boot(tester);
    expect(find.byKey(const Key('ciTitle')), findsOneWidget);
    expect(find.text('How are you doing today?'), findsOneWidget);
    expect(find.text('Energy Level'), findsOneWidget);
    await tester.tap(find.byKey(const Key('ci_energy_high')));
    await tester.tap(find.byKey(const Key('ci_sleep_low')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('ciContinue')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('ciTitle')), findsNothing);
    final saved = jsonDecode(prefs.getString(DailyCheckin.contextKey('me'))!);
    expect(saved, {'sleep': 'low', 'stress': null, 'energy': 'high'});
    expect(prefs.getString(DailyCheckin.dateKey('me')),
        SleepStressPromptGate.stamp(DateTime.now()));
  });

  testWidgets('skip saves no answers and it does not ask again the same day',
      (tester) async {
    final prefs = await _boot(tester);
    await tester.tap(find.byKey(const Key('ciSkip')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('ciTitle')), findsNothing);
    expect(prefs.getString(DailyCheckin.contextKey('me')), isNull);
  });

  testWidgets('already answered today: no sheet', (tester) async {
    await _boot(tester, checkinDate: SleepStressPromptGate.stamp(DateTime.now()));
    expect(find.byKey(const Key('ciTitle')), findsNothing);
  });
}
