import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/core/widgets/app_shell.dart';
import 'package:omega_app/core/widgets/top_bar.dart';
import 'package:omega_app/features/settings/presentation/widgets/settings_bits.dart';
import 'package:omega_app/features/assessment/presentation/assessment_intro_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _profile =
    '{"account_type":"myself","user_name":"L","age":30,"onboarding_complete":true}';

Future<ProviderContainer> _boot(WidgetTester tester) async {
  tester.view.physicalSize = const Size(750, 1624);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(
      {'omega_lang': 'ar', 'omega_local_signed_in': true, 'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()), 'omega_profile_v1': _profile});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const OmegaApp(),
  ));
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
}

String _location(ProviderContainer c) =>
    c.read(routerProvider).routerDelegate.currentConfiguration.uri.toString();

void main() {
  testWidgets('assessment intro back button leaves the screen', (tester) async {
    final c = await _boot(tester);
    // go() gives an empty stack, which is how the intro is reached after an
    // assessment finishes: the case where a pop-only back button did nothing.
    c.read(routerProvider).go('/assessment');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AssessmentIntroScreen), findsOneWidget);

    await tester.tap(find.byType(OmegaBackButton).first);
    await tester.pumpAndSettle();

    expect(_location(c), '/home');
    expect(find.byType(AssessmentIntroScreen), findsNothing);
  });

  testWidgets('back pops when there is a stack', (tester) async {
    final c = await _boot(tester);
    c.read(routerProvider).go('/home');
    await tester.pumpAndSettle();
    c.read(routerProvider).push('/assessment');
    await tester.pumpAndSettle();
    expect(find.byType(AssessmentIntroScreen), findsOneWidget);

    await tester.tap(find.byType(OmegaBackButton).first);
    await tester.pumpAndSettle();

    expect(find.byType(AssessmentIntroScreen), findsNothing);
    expect(_location(c), '/home');
  });

  testWidgets('the bottom-navigation tabs carry no back button',
      (tester) async {
    final c = await _boot(tester);
    // Not Icons.arrow_back: the gradient buttons draw one in RTL builds.
    for (final route in ['/progress', '/weekly-schedule']) {
      c.read(routerProvider).go(route);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(OmegaBackButton), findsNothing, reason: route);
    }
    c.read(routerProvider).go('/settings');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SettingsBackButton), findsNothing);
    // The bar is the way between tabs, and it still works from the last one.
    await tester.tap(find.descendant(
        of: find.byType(AppShell), matching: find.text('الرئيسية')));
    await tester.pumpAndSettle();
    expect(_location(c), '/home');
  });
}
