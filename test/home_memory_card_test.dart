import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/features/profile/data/profile_controller.dart';
import 'package:omega_app/features/profile/domain/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _item(String id, String cat, String title) =>
    {'id': id, 'person_id': 'p1', 'category': cat, 'title': title};

Future<ProviderContainer> _boot(WidgetTester tester,
    {required List<Map<String, dynamic>> items, bool voice = false}) async {
  tester.view.physicalSize = const Size(1100, 2800);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'omega_lang': 'en',
    'omega_local_signed_in': true,
    'omega_voice_mode': voice,
    'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_bank_items': jsonEncode(items),
    'omega_profile_v1': jsonEncode({
      'account_type': 'caregiver',
      'user_name': 'Laila',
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
          'training_days': <String>[],
          'daily_minutes': 30,
        }
      ],
      'current_person_id': 'p1',
    }),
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

void main() {
  testWidgets('empty bank keeps the build-your-memory-bank card',
      (tester) async {
    await _boot(tester, items: []);
    expect(find.text('Build Your Memory Bank'), findsOneWidget);
    expect(find.byKey(const Key('memoryManageBtn')), findsNothing);
  });

  testWidgets('empty card: header row, description and the + button open the add sheet',
      (tester) async {
    await _boot(tester, items: []);
    expect(
        find.text(
            'Add important people and moments to unlock personalized memory training.'),
        findsOneWidget);
    expect(find.text('Add First Person'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsWidgets);
    final icon = tester.getTopLeft(find.byIcon(Icons.favorite).first);
    final title = tester.getTopLeft(find.text('Build Your Memory Bank'));
    // icon tile left of the title, same row (prototype .memory-head)
    expect(icon.dx, lessThan(title.dx));
    expect((icon.dy - title.dy).abs(), lessThan(20));
    await tester.ensureVisible(find.byKey(const Key('memoryEmptyBtn')));
    await tester.tap(find.byKey(const Key('memoryEmptyBtn')));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('What would you like to add?'), findsOneWidget);
  });

  testWidgets('populated card shows chips, counts and the three buttons',
      (tester) async {
    await _boot(tester, voice: true, items: [
      _item('1', 'person', 'Sara'),
      _item('2', 'person', 'Omar'),
      _item('3', 'person', 'Hana'),
      _item('4', 'person', 'Yusuf'),
      _item('5', 'place', 'Home'),
      _item('6', 'event', 'Wedding'),
    ]);
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('Hana'), findsOneWidget);
    expect(find.text('Yusuf'), findsNothing);
    expect(find.text('+1 more'), findsOneWidget);
    expect(find.text('👥 4 people · 📍 1 places · 🎉 1 events'), findsOneWidget);
    expect(find.text('Keep them fresh in your mind today.'), findsOneWidget);
    expect(find.text('Voice ON'), findsOneWidget);
    expect(find.byKey(const Key('memoryAddBtn')), findsOneWidget);
    expect(find.byKey(const Key('memoryManageBtn')), findsOneWidget);
    expect(find.byKey(const Key('memoryTrainBtn')), findsOneWidget);
    await tester.tap(find.byKey(const Key('memoryAddBtn')));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('What would you like to add?'), findsOneWidget);
    expect(find.text('Add a Person'), findsOneWidget);
    expect(find.text('Add an Event'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Want to train too?" switches the person to assess and train',
      (tester) async {
    final c = await _boot(tester, items: []);
    expect(find.text('Want to train too?'), findsOneWidget);
    expect(c.read(profileProvider).currentPerson!.careMode, CareMode.memory);
    await tester.tap(find.text('Want to train too?'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(c.read(profileProvider).currentPerson!.careMode, CareMode.full);
    expect(find.text('Want to train too?'), findsNothing);
  });
}
