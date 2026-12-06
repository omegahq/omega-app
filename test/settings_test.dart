import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/features/profile/data/profile_controller.dart';
import 'package:omega_app/features/profile/presentation/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _caregiverProfile = jsonEncode({
  'account_type': 'caregiver',
  'user_name': 'Laila',
  'email': 'l@example.com',
  'age': 40,
  'onboarding_complete': true,
  'persons': [
    {
      'id': 'p1',
      'name': 'Mom',
      'relation': 'parent',
      'age': 70,
      'gender': 'female',
      'care_mode': 'memory',
      'days': ['sun'],
      'daily_minutes': 30,
    }
  ],
  'current_person_id': 'p1',
});

Future<ProviderContainer> _boot(WidgetTester tester, String profile,
    {String path = '/settings'}) async {
  tester.view.physicalSize = const Size(750, 1624);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(
      {'omega_lang': 'ar', 'omega_local_signed_in': true, 'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()), 'omega_profile_v1': profile});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const OmegaApp(),
  ));
  await tester.pumpAndSettle();
  final c = ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
  c.read(routerProvider).go(path);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 400));
  return c;
}

void main() {
  testWidgets('settings shows the profile card and app sections',
      (tester) async {
    await _boot(tester, _caregiverProfile);
    // screen title + the bottom navigation label
    expect(find.text('الإعدادات'), findsNWidgets(2));
    expect(find.text('Laila'), findsWidgets);
    expect(find.text('l@example.com'), findsWidgets);
    // profile rows and people moved to the profile screen
    expect(find.text('الاسم'), findsNothing);
    // App Settings, and sign-out below it, now sit past the first screenful.
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('المؤثرات الصوتية'), 200,
        scrollable: scrollable);
    expect(find.text('المؤثرات الصوتية'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('تسجيل الخروج'), 200,
        scrollable: scrollable);
    expect(find.text('تسجيل الخروج'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the profile card in settings opens the profile screen',
      (tester) async {
    await _boot(tester, _caregiverProfile);
    await tester.tap(find.text('l@example.com'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('الملف الشخصي'), findsOneWidget);
    expect(find.text('Mom'), findsWidgets);
  });

  testWidgets('edit name modal updates the profile', (tester) async {
    final c = await _boot(tester, _caregiverProfile, path: '/profile');
    await tester.tap(find.text('الاسم'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField), 'Laila M');
    await tester.tap(find.text('حفظ'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(c.read(profileProvider).userName, 'Laila M');
  });

  testWidgets('delete person removes them and clears current', (tester) async {
    final c = await _boot(tester, _caregiverProfile, path: '/profile');
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('حذف').last);
    await tester.pump(const Duration(milliseconds: 300));
    final p = c.read(profileProvider);
    expect(p.persons, isEmpty);
    expect(p.currentPersonId, isNull);
    expect(find.textContaining('لم تتم إضافة أشخاص بعد'), findsOneWidget);
  });

  testWidgets('language pill switches locale', (tester) async {
    await _boot(tester, _caregiverProfile);
    await tester.tap(find.text('EN'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Settings'), findsNWidgets(2));
  });
}
