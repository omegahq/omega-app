import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/core/widgets/app_frame.dart';
import 'package:omega_app/core/widgets/app_shell.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('a narrow window is left alone', (tester) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        home: AppFrame(
            child: LayoutBuilder(
                builder: (_, c) =>
                    Text('${c.maxWidth}', key: const Key('w'))))));
    // No column: the child gets the whole window width.
    expect(find.text('390.0'), findsOneWidget);
  });

  testWidgets('a wide window puts the app in a centred phone column',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        home: AppFrame(
            child: LayoutBuilder(
                builder: (_, c) =>
                    Text('${c.maxWidth}', key: const Key('w'))))));
    // The child sees the column width, not the window.
    expect(find.text('430.0'), findsOneWidget);
    final box = tester.getRect(find.byType(AppFrame));
    final body = tester.getRect(find.byKey(const Key('w')));
    expect(box.width, 1280);
    expect(body.left, greaterThan(0));
    expect(body.left, lessThan(1280 - AppFrame.phoneWidth + 1));
  });

  testWidgets('home on a 1280px window is a phone-wide column', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'omega_lang': 'en',
      'omega_local_signed_in': true,
      'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
      'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()),
      'omega_profile_v1': jsonEncode({
        'account_type': 'myself',
        'user_name': 'Osama',
        'age': 22,
        'onboarding_complete': true,
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const OmegaApp(),
    ));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(AppShell), findsOneWidget);
    expect(tester.getSize(find.byType(AppShell)).width, AppFrame.phoneWidth);
  });
}
