import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';
import 'package:omega_app/features/ai_analysis/data/ai_analysis_repository.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/features/ai_analysis/domain/sleep_stress.dart';
import 'package:omega_app/features/ai_analysis/presentation/sleep_stress_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _survey = SleepStressSurvey(
  sleepDurationHours: 7.5,
  sleepRegularity: 'Slightly irregular',
  caffeineAfter4pm: false,
  stressLevel: 4,
  feelsTiredOnWaking: false,
);

Map<String, dynamic> _serviceJson() => {
      'score': 85,
      'status_category': 'Healthy Sleep & Low Stress',
      'overall_summary': 'Your sleep is mostly on track.',
      'identified_habit_issues': ['Bedtime shifts by about an hour.'],
      'daily_recommendations': ['Keep the same wake time tomorrow.'],
      'suggested_supplements': null,
      'medical_disclaimer': 'Not medical advice.',
    };

class _FakeRepo extends AiAnalysisRepository {
  _FakeRepo(super.ref, this.next);
  SleepStressReport? Function()? next;
  @override
  Future<SleepStressReport?> analyzeSleepStress(
          SleepStressSurvey survey) async =>
      next!();
}

Widget _host(Widget child, SharedPreferences prefs,
        {SleepStressReport? Function()? next}) =>
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        if (next != null)
          aiAnalysisRepositoryProvider
              .overrideWith((ref) => _FakeRepo(ref, next)),
      ],
      child: MaterialApp(
        theme: AppTheme.build(ViewMode.self, const Locale('en')),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );

void main() {
  test('survey payload matches the service sample shape', () {
    final j = _survey.toJson();
    final u = j['user_survey'] as Map<String, dynamic>;
    expect(u['sleep_duration_hours'], 7.5);
    expect(u['sleep_regularity'], 'Slightly irregular');
    expect(u['caffeine_after_4pm'], isFalse);
    expect(u['stress_level_1_to_10'], 4);
    expect(u['feels_tired_on_waking'], isFalse);
  });

  test('report parses a full service response and round trips', () {
    final r = SleepStressReport.fromService(_serviceJson());
    expect(r.score, 85);
    expect(r.statusCategory, 'Healthy Sleep & Low Stress');
    expect(r.habitIssues, ['Bedtime shifts by about an hour.']);
    expect(r.recommendations, ['Keep the same wake time tomorrow.']);
    expect(r.supplements, isEmpty);
    final back =
        SleepStressReport.fromJson(jsonDecode(jsonEncode(r.toJson())));
    expect(back.score, 85);
    expect(back.medicalDisclaimer, 'Not medical advice.');
  });

  test('report parses supplements and tolerates missing fields', () {
    final r = SleepStressReport.fromService({
      'score': 45.4,
      'status_category': 'Poor Sleep & High Stress',
      'suggested_supplements': [
        {'name': 'Magnesium', 'purpose': 'Supports relaxation.'},
        {'bad': true},
      ],
    });
    expect(r.score, 45);
    expect(r.supplements.single.name, 'Magnesium');
    expect(r.overallSummary, '');
    expect(r.habitIssues, isEmpty);
    expect(SleepStressReport.fromService(const {}).score, 0);
  });

  test('prompt gate: once per calendar day', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    final day = DateTime(2026, 12, 3, 9);
    expect(SleepStressPromptGate.due(p, day), isTrue);
    await SleepStressPromptGate.markShown(p, day);
    expect(SleepStressPromptGate.due(p, DateTime(2026, 12, 3, 23)), isFalse);
    expect(SleepStressPromptGate.due(p, DateTime(2026, 12, 4, 1)), isTrue);
    expect(p.getString(SleepStressPromptGate.key), '2026-12-03');
  });

  testWidgets('submit failure (no service) keeps the form and shows the note',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
        _host(const SleepStressScreen(), prefs, next: () => null));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Sleep & stress check'), findsOneWidget);
    await tester.tap(find.text('Get my report'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
        find.text(
            'The AI service is unreachable right now. Check your connection and try again.'),
        findsOneWidget);
    expect(find.text('How long did you sleep?'), findsOneWidget);
  });

  testWidgets('submit success flips to the result view', (tester) async {
    tester.view.physicalSize = const Size(750, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(_host(const SleepStressScreen(), prefs,
        next: () => SleepStressReport.fromService(_serviceJson())));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Get my report'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('85'), findsOneWidget);
    expect(find.text('of 100'), findsOneWidget);
    expect(find.text('Healthy sleep & low stress'), findsOneWidget);
    expect(find.text('Your sleep is mostly on track.'), findsOneWidget);
    // The rest is lower in the list; scroll it into view.
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Bedtime shifts by about an hour.'), findsOneWidget);
    expect(find.text('Keep the same wake time tomorrow.'), findsOneWidget);
    expect(find.text('Not medical advice.'), findsOneWidget);
    // The report is cached.
    final c = ProviderScope.containerOf(
        tester.element(find.byType(SleepStressScreen)));
    expect(c.read(sleepStressProvider).report?.score, 85);
    expect(
        prefs.getString('sleep_stress_report_v1'), contains('"score":85'));
  });

  testWidgets('the sleep check rides on the daily check-in, once a day',
      (tester) async {
    // English home cards overflow a 375pt-wide phone; use a tablet width.
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'omega_lang': 'en',
      'omega_local_signed_in': true,
      'omega_profile_v1':
          '{"account_type":"myself","user_name":"Lamia","age":30,"onboarding_complete":true}',
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const OmegaApp(),
    ));
    await tester.pumpAndSettle();
    final c = ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
    c.read(routerProvider).go('/home');
    // The sheet opens 1.2 s after the home screen is built.
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // No sleep dialog on its own: the check-in sheet comes first.
    expect(find.text('How did you sleep?'), findsNothing);
    expect(find.byKey(const Key('ciTitle')), findsOneWidget);
    await tester.tap(find.byKey(const Key('ciContinue')));
    await tester.pumpAndSettle();
    // Continue turns the same sheet into the sleep check.
    expect(find.byKey(const Key('ssTitle')), findsOneWidget);
    expect(prefs.getString(SleepStressPromptGate.key), isNotNull);
    await tester.tap(find.byKey(const Key('ssClose')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ssTitle')), findsNothing);
    expect(find.byKey(const Key('ciTitle')), findsNothing);
  });
}
