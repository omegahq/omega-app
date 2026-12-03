import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/widgets/person_avatar.dart';
import 'package:omega_app/core/widgets/profile_avatar.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/features/profile/data/profile_controller.dart';
import 'package:omega_app/features/profile/domain/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _boot(WidgetTester tester, Map<String, dynamic> profile) async {
  tester.view.physicalSize = const Size(1100, 2800);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'omega_lang': 'en',
    'omega_local_signed_in': true,
    'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_profile_v1': jsonEncode(profile),
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const OmegaApp(),
  ));
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

const _mom = {
  'id': 'p1',
  'name': 'Mom',
  'relation': 'parent',
  'age': 70,
  'gender': 'female',
  'care_mode': 'memory',
  'training_days': <String>[],
  'daily_minutes': 30,
};

void main() {
  testWidgets('a "myself" account gets the chevron and a drawer with a Me row',
      (tester) async {
    await _boot(tester, {
      'account_type': 'myself',
      'user_name': 'Laila',
      'age': 40,
      'onboarding_complete': true,
    });
    expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);
    await tester.tap(find.text('Laila'));
    await _settle(tester);
    expect(find.text('People I care for'), findsOneWidget);
    expect(find.text('Laila · Me'), findsOneWidget);
    expect(find.text('40 years'), findsOneWidget);
    expect(find.byKey(const Key('switcherAdd')), findsOneWidget);
    await tester.tap(find.byKey(const Key('switcherClose')));
    await _settle(tester);
    expect(find.text('People I care for'), findsNothing);
  });

  testWidgets('the drawer switches between a care person and Me',
      (tester) async {
    final c = await _boot(tester, {
      'account_type': 'caregiver',
      'user_name': 'Laila',
      'age': 40,
      'onboarding_complete': true,
      'persons': [_mom],
      'current_person_id': 'p1',
    });
    expect(c.read(profileProvider).currentPerson?.id, 'p1');
    await tester.tap(find.text('Mom').first);
    await _settle(tester);
    expect(find.text('Laila · Me'), findsOneWidget);
    expect(find.text('70 years'), findsOneWidget);
    expect(find.text('Memory Care'), findsOneWidget);
    await tester.tap(find.byKey(const Key('switcherMe')));
    await _settle(tester);
    expect(c.read(profileProvider).accountType, AccountType.myself);
    expect(c.read(profileProvider).persons, hasLength(1));
    // and back to the person from the same drawer
    await tester.tap(find.text('Laila'));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('switcher_p1')));
    await _settle(tester);
    expect(c.read(profileProvider).accountType, AccountType.caregiver);
    expect(c.read(profileProvider).currentPerson?.id, 'p1');
  });

  testWidgets('the header shows the selected person\'s avatar, not the owner\'s photo',
      (tester) async {
    await _boot(tester, {
      'account_type': 'caregiver',
      'user_name': 'Laila',
      'age': 40,
      'avatar_local_path': '/does/not/matter.jpg',
      'onboarding_complete': true,
      'persons': [_mom],
      'current_person_id': 'p1',
    });
    expect(find.byType(PersonAvatar), findsWidgets);
    expect(find.byType(ProfileAvatar), findsNothing);
    await tester.tap(find.text('Mom').first);
    await _settle(tester);
    await tester.tap(find.byKey(const Key('switcherMe')));
    await _settle(tester);
    expect(find.byType(ProfileAvatar), findsWidgets);
  });

  testWidgets('header label and greeting line follow the prototype', (tester) async {
    await _boot(tester, {
      'account_type': 'myself',
      'user_name': 'Laila',
      'age': 40,
      'onboarding_complete': true,
    });
    expect(find.text('My profile'), findsOneWidget);
    expect(
        tester.widget<Text>(find.byKey(const Key('homeGreeting'))).data,
        matches(RegExp(r'^Good (Morning|Afternoon|Evening), Laila 👋$')));
    expect(find.text('Caring for'), findsNothing);
  });

  testWidgets('caregiver header says Caring for and greets the person', (tester) async {
    await _boot(tester, {
      'account_type': 'caregiver',
      'user_name': 'Laila',
      'age': 40,
      'onboarding_complete': true,
      'persons': [_mom],
      'current_person_id': 'p1',
    });
    expect(find.text('Caring for'), findsOneWidget);
    expect(
        tester.widget<Text>(find.byKey(const Key('homeGreeting'))).data,
        matches(RegExp(r'^Good (Morning|Afternoon|Evening), Mom 👋$')));
  });
}
