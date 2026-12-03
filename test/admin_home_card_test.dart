import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/features/exercise/presentation/admin_questions_screen.dart';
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

Future<void> _openSettings(WidgetTester tester, ProviderContainer c) async {
  c.read(routerProvider).go('/settings');
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('admins get the question bank row in Settings, not on home',
      (tester) async {
    final c = await _boot(tester, 'admin');
    expect(find.text('بنك الأسئلة'), findsNothing);
    await _openSettings(tester, c);
    await tester.scrollUntilVisible(
        find.byKey(const ValueKey('admin-question-bank')), 200);
    await tester.tap(find.byKey(const ValueKey('admin-question-bank')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AdminQuestionsScreen), findsOneWidget);
  });

  testWidgets('other users see no admin rows in Settings or on home',
      (tester) async {
    final c = await _boot(tester, 'user');
    expect(find.text('بنك الأسئلة'), findsNothing);
    await _openSettings(tester, c);
    expect(find.text('بنك الأسئلة'), findsNothing);
    expect(find.byKey(const ValueKey('demo-mode')), findsNothing);
  });
}
