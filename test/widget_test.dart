import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/auth/presentation/signup_screen.dart';
import 'package:omega_app/features/home/domain/session_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('starts on signup in Arabic/RTL', (tester) async {
    SharedPreferences.setMockInitialValues({'omega_lang': 'ar'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const OmegaApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('أنشئ حسابك'), findsOneWidget);
    final dir = Directionality.of(tester.element(find.text('أنشئ حسابك')));
    expect(dir, TextDirection.rtl);
  });

  testWidgets('with no saved language the app still starts on signup',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const OmegaApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(SignupScreen), findsOneWidget);
    // No layout overflow in the language the app starts in: a RenderFlex
    // overflow fails the test on its own, and the footer row is the tight one.
    expect(tester.takeException(), isNull);
  });

  test('session plan spreads 7 sessions over training days', () {
    // 2026-12-01 is a Tuesday.
    final tue =
        todaySessions(trainingDays: ['tue'], now: DateTime(2026, 12, 1));
    expect(tue.length, 7);
    final mon =
        todaySessions(trainingDays: ['tue'], now: DateTime(2026, 11, 30));
    expect(mon, isEmpty);
  });
}
