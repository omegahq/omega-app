import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> boot(WidgetTester tester, Map<String, Object> prefsInit) async {
  tester.view.physicalSize = const Size(375, 812) * 2;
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
  testWidgets('going back from profile setup and picking a type again works', (tester) async {
    await boot(tester, {});
    await tester.enterText(find.byType(TextField).at(0), 'Mohamed');
    await tester.enterText(find.byType(TextField).at(1), 'a@b.co');
    await tester.enterText(find.byType(TextField).at(2), 'secret1');
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();

    // account type -> myself -> profile setup
    await tester.tap(find.text('لنفسي'));
    await tester.pump();
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();
    expect(find.text('هيا نبني ملفك'), findsOneWidget);

    // back to account type
    await tester.tap(find.byIcon(Icons.arrow_back).first);
    await tester.pumpAndSettle();
    expect(find.text('لمن هذا الحساب؟'), findsOneWidget);

    // pick a type again
    await tester.tap(find.text('لنفسي'));
    await tester.pump();
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();

    // Regression: this second tap used to fail the remote profile save and
    // surface genericError (self-referential RLS policy, fixed in
    // 20261201000004).
    expect(find.text('Something went wrong. Please try again.'), findsNothing);
    expect(find.text('هيا نبني ملفك'), findsOneWidget);
  });
}
