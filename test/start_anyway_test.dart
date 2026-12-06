import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/features/exercise/presentation/exercise_instructions_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _all = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];

Future<void> _boot(WidgetTester tester, List<String> days) async {
  tester.view.physicalSize = const Size(750, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final profile = jsonEncode({
    'account_type': 'myself',
    'user_name': 'L',
    'age': 30,
    'onboarding_complete': true,
    'days': days,
    'skill_scores': {
      'memory': 60,
      'attention': 50,
      'problem': 40,
      'visual': 70,
      'reasoning': 55,
    },
  });
  SharedPreferences.setMockInitialValues(
      {'omega_lang': 'ar', 'omega_local_signed_in': true, 'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()), 'omega_profile_v1': profile});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const OmegaApp(),
  ));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('a rest day offers Start Anyway, which starts a session',
      (tester) async {
    const dayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
    // dart weekday: Mon=1..Sun=7
    final today = dayKeys[DateTime.now().weekday - 1];
    await _boot(tester, [..._all]..remove(today));
    expect(find.text('ابدأ على أي حال'), findsOneWidget);
    await tester.tap(find.text('ابدأ على أي حال'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ExerciseInstructionsScreen), findsOneWidget);
  });

  testWidgets('a training day does not show Start Anyway', (tester) async {
    await _boot(tester, [..._all]);
    expect(find.text('ابدأ على أي حال'), findsNothing);
  });
}
