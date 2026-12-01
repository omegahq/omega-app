import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/exercise/presentation/admin_questions_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _boot(WidgetTester tester, String role) async {
  tester.view.physicalSize = const Size(750, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'omega_local_signed_in': true,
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
  testWidgets('admins get the question bank card on home', (tester) async {
    await _boot(tester, 'admin');
    expect(find.text('بنك الأسئلة'), findsOneWidget);
    await tester.tap(find.text('بنك الأسئلة'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AdminQuestionsScreen), findsOneWidget);
  });

  testWidgets('other users do not see it, and settings no longer has it',
      (tester) async {
    final c = await _boot(tester, 'user');
    expect(find.text('بنك الأسئلة'), findsNothing);
    c.read(routerProvider).go('/settings');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('بنك الأسئلة'), findsNothing);
  });

  testWidgets('settings has no question bank row even for admins',
      (tester) async {
    final c = await _boot(tester, 'admin');
    c.read(routerProvider).go('/settings');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('بنك الأسئلة'), findsNothing);
  });
}
