import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/features/profile/data/profile_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _person(String mode) => {
      'id': 'p1',
      'name': 'Mom',
      'relation': 'parent',
      'age': 70,
      'gender': 'female',
      'care_mode': mode,
      'days': ['sun'],
      'daily_minutes': 30,
    };

Future<ProviderContainer> _boot(WidgetTester tester, Map<String, dynamic> profile) async {
  tester.view.physicalSize = const Size(1100, 2800);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final today = SleepStressPromptGate.stamp(DateTime.now());
  SharedPreferences.setMockInitialValues({
    'omega_lang': 'en',
    'omega_local_signed_in': true,
    'sleep_stress_prompt_date': today,
    'omega_daily_checkin_date_me': today,
    'omega_daily_checkin_date_p1': today,
    'omega_profile_v1': jsonEncode(profile),
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const OmegaApp(),
  ));
  await tester.pumpAndSettle();
  final c = ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
  c.read(routerProvider).go('/settings');
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 400));
  return c;
}

const _me = {
  'account_type': 'myself',
  'user_name': 'Laila',
  'age': 40,
  'onboarding_complete': true,
  'days': ['mon', 'wed'],
  'daily_minutes': 15,
};

void main() {
  testWidgets('settings opens the weekly plan sheet for myself', (tester) async {
    final c = await _boot(tester, _me);
    final row = find.byKey(const ValueKey('weekly-plan'));
    await tester.scrollUntilVisible(row, 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(row);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('wpTitle')), findsOneWidget);
    // Save with the current choices: still valid, stays the same.
    await tester.tap(find.byKey(const Key('wpSave')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('wpTitle')), findsNothing);
    final p = c.read(profileProvider);
    expect(p.days, ['mon', 'wed']);
    expect(p.dailyMinutes, 15);
  });

  testWidgets('updatePlan changes the owner or the selected person',
      (tester) async {
    final c = await _boot(tester, _me);
    await c
        .read(profileProvider.notifier)
        .updatePlan(days: ['sun', 'sat'], minutes: 45);
    expect(c.read(profileProvider).activeDays, ['sun', 'sat']);
    expect(c.read(profileProvider).activeDailyMinutes, 45);
  });

  testWidgets('for a care person it edits that person, not the owner',
      (tester) async {
    final c = await _boot(tester, {
      ..._me,
      'account_type': 'caregiver',
      'persons': [_person('full')],
      'current_person_id': 'p1',
    });
    await c
        .read(profileProvider.notifier)
        .updatePlan(days: ['tue', 'thu'], minutes: 60);
    final p = c.read(profileProvider);
    expect(p.persons.first.days, ['tue', 'thu']);
    expect(p.persons.first.dailyMinutes, 60);
    expect(p.days, ['mon', 'wed']);
    expect(p.dailyMinutes, 15);
  });

  testWidgets('a memory-mode person has no weekly plan row', (tester) async {
    await _boot(tester, {
      ..._me,
      'account_type': 'caregiver',
      'persons': [_person('memory')],
      'current_person_id': 'p1',
    });
    expect(find.byKey(const ValueKey('weekly-plan')), findsNothing);
    await tester.scrollUntilVisible(find.text('Sleep & stress').first, 200,
        scrollable: find.byType(Scrollable).first)
        .catchError((_) {});
    expect(find.byKey(const ValueKey('weekly-plan')), findsNothing);
  });
}
