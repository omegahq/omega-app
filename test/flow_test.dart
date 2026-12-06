import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> boot(WidgetTester tester, Map<String, Object> prefsInit,
    {Size size = const Size(375, 812)}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    // These flows assert the Arabic UI, so the language is stated here instead
    // of being inherited from whatever the app's default happens to be.
    'omega_lang': 'ar',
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
}

void main() {
  testWidgets('local-mode signup -> account type -> self profile -> home',
      (tester) async {
    await boot(tester, {});
    await tester.enterText(find.byType(TextField).at(0), 'Mohamed Mounir');
    await tester.enterText(find.byType(TextField).at(1), 'a@b.co');
    await tester.enterText(find.byType(TextField).at(2), 'secret1');
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();
    expect(find.text('لمن هذا الحساب؟'), findsOneWidget);

    await tester.tap(find.text('لنفسي'));
    await tester.pump();
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();
    expect(find.text('هيا نبني ملفك'), findsOneWidget);

    await tester.ensureVisible(find.text('أحد'));
    await tester.tap(find.text('أحد'));
    await tester.ensureVisible(find.text('30'));
    await tester.tap(find.text('30'));
    await tester.pump();
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();
    // guard sends us home; no assessment yet -> assess hero
    expect(find.text('ابدأ تقييمك'), findsOneWidget);
  });

  testWidgets('signed-in user without onboarding is held in onboarding',
      (tester) async {
    await boot(tester, {'omega_local_signed_in': true});
    expect(find.text('لمن هذا الحساب؟'), findsOneWidget);
  });

  testWidgets('caregiver with a memory-care person sees the memory hero',
      (tester) async {
    await boot(tester, {
      'omega_local_signed_in': true,
      'omega_profile_v1':
          '{"account_type":"caregiver","user_name":"L","onboarding_complete":true,'
              '"current_person_id":"p1","persons":[{"id":"p1","name":"Omar","relation":"parent",'
              '"age":70,"gender":"male","care_mode":"memory","training_days":[],"daily_minutes":30}]}',
    });
    expect(find.text('محادثة ذاكرة Omar'), findsOneWidget);
  });
}
