import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/core/widgets/app_shell.dart';
import 'package:omega_app/core/widgets/top_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _boot(WidgetTester tester) async {
  tester.view.physicalSize = const Size(750, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    // These tests assert the Arabic UI, so the language is stated here instead
    // of being inherited from whatever the app's default happens to be.
    'omega_lang': 'ar',
    'omega_local_signed_in': true,
    'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_profile_v1':
        '{"account_type":"myself","user_name":"Lina","age":30,"onboarding_complete":true}',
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

String _loc(ProviderContainer c) =>
    c.read(routerProvider).routerDelegate.currentConfiguration.uri.path;

Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  testWidgets('the bar moves between the four tabs', (tester) async {
    final c = await _boot(tester);
    expect(find.byType(AppShell), findsOneWidget);
    expect(_loc(c), '/home');

    await tester.tap(find.descendant(
        of: find.byType(AppShell), matching: find.text('التقدم')));
    await _settle(tester);
    expect(_loc(c), '/progress');

    await tester.tap(find.descendant(
        of: find.byType(AppShell), matching: find.text('الجدول')));
    await _settle(tester);
    expect(_loc(c), '/weekly-schedule');

    await tester.tap(find.descendant(
        of: find.byType(AppShell), matching: find.text('الإعدادات')));
    await _settle(tester);
    expect(_loc(c), '/settings');

    await tester.tap(find.descendant(
        of: find.byType(AppShell), matching: find.text('الرئيسية')));
    await _settle(tester);
    expect(_loc(c), '/home');
  });

  testWidgets('home no longer has a settings icon in its header',
      (tester) async {
    await _boot(tester);
    expect(
        find.descendant(
            of: find.byType(HeaderIconButton),
            matching: find.byIcon(Icons.settings_outlined)),
        findsNothing);
  });

  testWidgets('screens outside the tabs have no bar', (tester) async {
    final c = await _boot(tester);
    c.read(routerProvider).go('/assessment');
    await _settle(tester);
    expect(find.byType(AppShell), findsNothing);
  });
}
