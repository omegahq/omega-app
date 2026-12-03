import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/core/state/app_settings.dart';
import 'package:omega_app/features/demo/data/demo_mode.dart';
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
}
