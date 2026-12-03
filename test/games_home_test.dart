import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _boot(WidgetTester tester, {bool memory = true}) async {
  tester.view.physicalSize = const Size(1100, 2800);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'omega_lang': 'en',
    'omega_local_signed_in': true,
    'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_p1': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_profile_v1': jsonEncode({
      'account_type': memory ? 'caregiver' : 'myself',
      'user_name': 'Laila',
      'age': 40,
      'onboarding_complete': true,
      if (memory) ...{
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
      },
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
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('home shows Other Games, View All (13) and the hub', (tester) async {
    await _boot(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('gamesViewAll')), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await _settle(tester);
    expect(find.text('Other Games 🎮'), findsOneWidget);
    expect(find.text('Memory Match'), findsOneWidget);
    expect(find.text('Level 1'), findsWidgets);
    expect(find.text('View All Games (13)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('gamesViewAll')));
    await _settle(tester);
    expect(find.text('Games Hub'), findsOneWidget);
    expect(find.text("Just for fun. Doesn't affect your progress."), findsOneWidget);
    for (final c in ['Memory', 'Focus']) {
      expect(find.text(c), findsOneWidget);
    }
    await tester.scrollUntilVisible(find.byKey(const Key('hubRow_series')), 200,
        scrollable: find.descendant(
            of: find.byKey(const Key('gamesHub')),
            matching: find.byType(Scrollable)));
    await tester.drag(
        find.descendant(
            of: find.byKey(const Key('gamesHub')),
            matching: find.byType(Scrollable)),
        const Offset(0, -300));
    await _settle(tester);
    expect(find.text('Speed'), findsOneWidget);
    expect(find.text('Logic'), findsOneWidget);
    await tester.tap(find.byKey(const Key('hubRow_series')));
    await _settle(tester);
    expect(find.text('Number Pattern'), findsOneWidget);
    expect(find.byKey(const Key('gameLevel')), findsOneWidget);
    await tester.tap(find.byKey(const Key('gameClose')));
    await _settle(tester);
    expect(find.byKey(const Key('gamesGrid')), findsOneWidget);
  });

  testWidgets('hub sheet opens at half height and grows when dragged up',
      (tester) async {
    await _boot(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('gamesViewAll')), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('gamesViewAll')));
    await _settle(tester);
    final screenH = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final hub = find.byKey(const Key('gamesHub'));
    final before = tester.getSize(hub).height;
    expect(before, closeTo(screenH * 0.5, screenH * 0.05));
    await tester.drag(hub, const Offset(0, -300));
    await _settle(tester);
    final after = tester.getSize(hub).height;
    expect(after, greaterThan(before));
    expect(after, lessThanOrEqualTo(screenH * 0.92 + 1));
  });

  testWidgets('a grid card opens its game', (tester) async {
    await _boot(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('gameCard_math')), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(const Key('gameCard_math')));
    await _settle(tester);
    expect(find.text('Math Sprint'), findsOneWidget);
    await tester.tap(find.byKey(const Key('gameClose')));
    await _settle(tester);
  });

  testWidgets('no games before the first assessment', (tester) async {
    await _boot(tester, memory: false);
    expect(find.byKey(const Key('gamesGrid')), findsNothing);
    expect(find.text('Other Games 🎮'), findsNothing);
  });
}
