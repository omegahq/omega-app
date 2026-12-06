import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/features/assessment/presentation/assessment_intro_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _profile =
    '{"account_type":"myself","user_name":"L","age":30,"onboarding_complete":true}';

/// The English labels are longer than the Arabic ones, so the same screens are
/// laid out in English here. A RenderFlex overflow fails these tests on its own
/// through [WidgetTester.takeException].
Future<ProviderContainer> _boot(WidgetTester tester,
    {required Map<String, Object> prefsInit}) async {
  tester.view.physicalSize = const Size(750, 1624);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'omega_lang': 'en',
    'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()),
    ...prefsInit,
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const OmegaApp(),
  ));
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
}

void main() {
  testWidgets('the signup screen lays out in English', (tester) async {
    await _boot(tester, prefsInit: const {});
    expect(find.text('Create your account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home and the assessment intro lay out in English',
      (tester) async {
    final c = await _boot(tester, prefsInit: const {
      'omega_local_signed_in': true,
      'omega_profile_v1': _profile,
    });
    expect(tester.takeException(), isNull);

    c.read(routerProvider).go('/assessment');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AssessmentIntroScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
