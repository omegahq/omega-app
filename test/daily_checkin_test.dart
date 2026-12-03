import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/ai_analysis_repository.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/features/ai_analysis/domain/sleep_stress.dart';
import 'package:omega_app/features/home/data/daily_checkin.dart';
import 'package:omega_app/features/home/presentation/widgets/daily_checkin_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stands in for the AI service so the sheet can show a report offline.
class _FakeAi extends AiAnalysisRepository {
  _FakeAi(super.ref);
  @override
  Future<SleepStressReport?> analyzeSleepStress(SleepStressSurvey survey) async =>
      const SleepStressReport(
        score: 72,
        statusCategory: 'Moderate Sleep/Stress Issues',
        overallSummary: 'Fair nights with a little tension.',
        habitIssues: ['Late caffeine'],
        recommendations: ['Walk after dinner'],
        supplements: [],
        medicalDisclaimer: 'Not medical advice.',
      );
}

Future<SharedPreferences> _boot(WidgetTester tester,
    {String? checkinDate, String? sleepDate, bool fakeAi = false}) async {
  tester.view.physicalSize = const Size(1100, 2800);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'omega_lang': 'en',
    'omega_local_signed_in': true,
    'sleep_stress_prompt_date':
        sleepDate ?? SleepStressPromptGate.stamp(DateTime.now()),
    if (checkinDate != null) DailyCheckin.dateKey('me'): checkinDate,
    'omega_profile_v1': jsonEncode({
      'account_type': 'myself',
      'user_name': 'Laila',
      'age': 40,
      'onboarding_complete': true,
    }),
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      if (fakeAi)
        aiAnalysisRepositoryProvider.overrideWith((ref) => _FakeAi(ref)),
    ],
    child: const OmegaApp(),
  ));
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return prefs;
}

/// Drags the sheet up to its full height, the way a user would, so every
/// question is on screen. It opens at half height, like the games hub.
Future<void> _expandSheet(WidgetTester tester) async {
  await tester.drag(find.byType(ListView).last, const Offset(0, -400));
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('the check-in sheet asks sleep, stress and energy and saves',
      (tester) async {
    final prefs = await _boot(tester);
    expect(find.byKey(const Key('ciTitle')), findsOneWidget);
    expect(find.text('How are you doing today?'), findsOneWidget);
    await _expandSheet(tester);
    expect(find.text('Energy Level'), findsOneWidget);
    await tester.tap(find.byKey(const Key('ci_energy_high')));
    await tester.tap(find.byKey(const Key('ci_sleep_low')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const Key('ciContinue')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('ciTitle')), findsNothing);
    final saved = jsonDecode(prefs.getString(DailyCheckin.contextKey('me'))!);
    expect(saved, {'sleep': 'low', 'stress': null, 'energy': 'high'});
    expect(prefs.getString(DailyCheckin.dateKey('me')),
        SleepStressPromptGate.stamp(DateTime.now()));
  });

  testWidgets('skip saves no answers and it does not ask again the same day',
      (tester) async {
    final prefs = await _boot(tester);
    await tester.tap(find.byKey(const Key('ciSkip')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('ciTitle')), findsNothing);
    expect(prefs.getString(DailyCheckin.contextKey('me')), isNull);
  });

  testWidgets('the sheet opens at the games hub height, half the screen',
      (tester) async {
    await _boot(tester, sleepDate: '');
    final screen = tester.getSize(find.byType(MaterialApp)).height;
    final first = tester.getRect(find.byType(DailyCheckinSheet));
    // The games hub uses initialChildSize 0.5, so this matches it.
    expect(first.height, closeTo(screen * 0.5, 60));
    await tester.tap(find.byKey(const Key('ciContinue')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final second = tester.getRect(find.byType(DailyCheckinSheet));
    expect(second.height, closeTo(first.height, 2));
    expect(second.top, closeTo(first.top, 2));
  });

  testWidgets('continue swaps the same sheet to the sleep check',
      (tester) async {
    await _boot(tester, sleepDate: '');
    await tester.tap(find.byKey(const Key('ciContinue')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // The check-in step is gone and the sleep step is in the same sheet.
    expect(find.byKey(const Key('ciTitle')), findsNothing);
    expect(find.byKey(const Key('ssTitle')), findsOneWidget);
    expect(find.byKey(const Key('ciContinue')), findsNothing);
    // Nothing is stacked on top of it any more.
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('skip closes everything and leaves the sleep check undone',
      (tester) async {
    final prefs = await _boot(tester, sleepDate: '');
    await tester.tap(find.byKey(const Key('ciSkip')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('ciTitle')), findsNothing);
    expect(find.byKey(const Key('ssTitle')), findsNothing);
    expect(prefs.getString(SleepStressPromptGate.key), '');
  });

  testWidgets('the sleep report shows in the same sheet', (tester) async {
    final prefs = await _boot(tester, sleepDate: '', fakeAi: true);
    await tester.tap(find.byKey(const Key('ciContinue')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Get my report'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('72'), findsOneWidget);
    expect(find.byKey(const Key('ssDone')), findsOneWidget);
    expect(find.byKey(const Key('ciTitle')), findsNothing);
    expect(prefs.getString(SleepStressPromptGate.key),
        SleepStressPromptGate.stamp(DateTime.now()));
  });

  testWidgets('already answered today: no sheet', (tester) async {
    await _boot(tester, checkinDate: SleepStressPromptGate.stamp(DateTime.now()));
    expect(find.byKey(const Key('ciTitle')), findsNothing);
  });
}
