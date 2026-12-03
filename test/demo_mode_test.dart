import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/core/state/app_settings.dart';
import 'package:omega_app/features/demo/data/demo_data.dart';
import 'package:omega_app/features/demo/data/demo_mode.dart';
import 'package:omega_app/features/exercise/domain/exercise_models.dart';
import 'package:omega_app/features/memory_bank/data/memory_bank_controller.dart';
import 'package:omega_app/features/progress/data/progress_provider.dart';
import 'package:omega_app/features/demo/domain/demo_memories.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _boot(WidgetTester tester, String role) async {
  tester.view.physicalSize = const Size(750, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'omega_local_signed_in': true,
    'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_profile_v1':
        '{"account_type":"myself","user_name":"Lina","age":30,"onboarding_complete":true,"role":"$role"}',
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const OmegaApp(),
  ));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 500));
  return ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
}

void main() {
  test('demo memories: 12 items, 3 questions each, photo asset exists', () {
    expect(demoMemories.length, 12);
    for (final m in demoMemories) {
      expect(m.questions.length, 3, reason: m.id);
      expect(m.isAsset, isTrue);
      expect(File(m.assetPath!).existsSync(), isTrue, reason: m.assetPath);
      expect(m.description, isNotEmpty);
    }
    expect({for (final m in demoMemories) m.id}.length, 12);
  });

  testWidgets('admin sees the Demo mode row in Settings, and it turns demo mode on',
      (tester) async {
    final c = await _boot(tester, 'admin');
    expect(c.read(demoModeActiveProvider), isFalse);
    expect(find.byKey(const ValueKey('demo-mode')), findsNothing); // not on home
    c.read(routerProvider).go('/settings');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    final tile = find.byKey(const ValueKey('demo-mode'));
    await tester.scrollUntilVisible(tile, 200);
    expect(tile, findsOneWidget);
    await tester.tap(tile);
    await tester.pump(const Duration(milliseconds: 100));
    expect(c.read(appSettingsProvider).demoMode, isTrue);
    expect(c.read(demoModeActiveProvider), isTrue);
      });

  testWidgets('regular users have no switch and demo mode never applies',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final c = await _boot(tester, 'user');
    expect(find.byKey(const ValueKey('demo-mode')), findsNothing);
    c.read(appSettingsProvider.notifier).setDemoMode(true);
    expect(c.read(demoModeActiveProvider), isFalse);
  });

  testWidgets('demo mode: static data, and nothing reaches the real prefs',
      (tester) async {
    final c = await _boot(tester, 'admin');
    final real = c.read(sharedPrefsProvider);
    c.read(appSettingsProvider.notifier).setDemoMode(true);
    await tester.pump(const Duration(milliseconds: 100));
    expect(c.read(demoModeActiveProvider), isTrue);
    // memories: the 12 prototype ones only
    expect((await c.read(memoryItemsProvider.future)).length, 12);
    // progress sessions: the sample rows (13 exercises over 5 days)
    expect((await c.read(progressSessionsProvider.future)).length, 13);
    // skill scores: the sample ones
    expect(c.read(effectiveProfileProvider).skillScores['memory'], 82);
    expect(demoProgressData().weeklyAccuracy, [45, 58, 70, 82]);
    expect(demoProgressData().totalSessions, 15);
    expect(demoProgressData().streak, 7);
    // a write goes to the throwaway store, not the real one
    final before = real.getKeys().toSet();
    c.read(exerciseHistoryStoreProvider).saveSessionLog(
        skill: 'memory', score: 1, accuracy: 50, minutes: 1);
    c.read(exerciseHistoryStoreProvider).saveExerciseResult('memory', 50, 1);
    expect(real.getKeys().toSet(), before);
    expect(real.getString('omega_session_log'), isNull);
    // turning demo off brings the real (empty) data back
    c.read(appSettingsProvider.notifier).setDemoMode(false);
    await tester.pump(const Duration(milliseconds: 100));
    expect(c.read(exerciseHistoryStoreProvider).sessionLog(), isEmpty);
  });
}
