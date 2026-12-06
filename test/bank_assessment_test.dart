import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/features/assessment/data/bank_assessment_provider.dart';
import 'package:omega_app/features/assessment/domain/bank_round.dart';
import 'package:omega_app/features/assessment/presentation/bank_assessment_screen.dart';
import 'package:omega_app/features/exercise/domain/bank_question.dart';
import 'package:omega_app/features/profile/data/profile_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

BankQuestion q(String t,
        {String age = 'adult',
        String diff = 'easy',
        int answer = 1,
        String imageId = '',
        String imagePath = '',
        int? exposure,
        int? limit,
        bool review = false}) =>
    BankQuestion(
      kind: 'assessment-memory',
      text: t,
      options: const ['a', 'b', 'c', 'd'],
      answer: answer,
      ageGroup: age,
      difficulty: diff,
      imageId: imageId,
      imagePath: imagePath,
      exposureSeconds: exposure,
      timeLimitSeconds: limit,
      needsReview: review,
    );

void main() {
  group('round rules', () {
    test('age groups follow the avatar cut', () {
      expect(ageGroupFor(null), isNull);
      expect(ageGroupFor(0), isNull);
      expect(ageGroupFor(12), 'child');
      expect(ageGroupFor(13), 'teen');
      expect(ageGroupFor(17), 'teen');
      expect(ageGroupFor(18), 'adult');
    });

    test('eligible rows: age, validity, review flag, missing picture', () {
      final rows = [
        q('ok'),
        q('kid', age: 'child'),
        q('flag', review: true),
        q('nopic', imageId: 'x'),
        q('pic', imageId: 'x', imagePath: 'x.jpg'),
        const BankQuestion(text: '', kind: 'assessment-memory'),
      ];
      expect(eligibleRows(rows, 'adult').map((e) => e.text), ['ok', 'pic']);
      expect(eligibleRows(rows, 'child').map((e) => e.text), ['kid']);
      expect(eligibleRows(rows, null).length, 3);
    });

    test('a round spreads over difficulties and never repeats', () {
      final rows = [
        for (var i = 0; i < 10; i++) q('e$i', diff: 'easy'),
        for (var i = 0; i < 10; i++) q('m$i', diff: 'medium'),
        for (var i = 0; i < 10; i++) q('h$i', diff: 'hard'),
      ];
      final r = pickRound(rows, rng: Random(1));
      expect(r.length, bankRoundSize);
      expect(r.map((e) => e.text).toSet().length, bankRoundSize);
      for (final d in bankDifficulties) {
        expect(r.where((e) => e.difficulty == d).length, 2);
      }
    });

    test('a small pool is used whole', () {
      final r = pickRound([q('a'), q('b', diff: 'hard')]);
      expect(r.length, 2);
    });

    test('study text is a payload key and counts as study content', () {
      const b = BankQuestion(
          text: 't', studyText: 'abc', studyTextAr: 'ابج', exposureSeconds: 5);
      final p = b.toPayload();
      expect(p['studyText'], 'abc');
      expect(p['studyTextAR'], 'ابج');
      final back =
          BankQuestion.fromRow({'kind': 'assessment-memory', 'payload': p});
      expect(back.studyText, 'abc');
      expect(back.studyTextAr, 'ابج');
      expect(back.extra.containsKey('studyText'), isFalse);
      expect(studySeconds(b), 5);
      expect(const BankQuestion(text: 't').toPayload().containsKey('studyText'),
          isFalse);
    });

    test('study seconds only when there is something to hide', () {
      expect(studySeconds(q('t', exposure: 8)), 0);
      expect(
          studySeconds(q('t', exposure: 8, imageId: 'x', imagePath: 'x.jpg')), 8);
      expect(studySeconds(q('t', imageId: 'x', imagePath: 'x.jpg')), 0);
    });
  });

  group('screen', () {
    Future<ProviderContainer> boot(WidgetTester tester,
        {List<BankQuestion>? rows, String profile = _adult}) async {
      tester.view.physicalSize = const Size(750, 2400);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues(
          {'omega_lang': 'ar', 'omega_local_signed_in': true, 'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()), 'omega_profile_v1': profile});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          if (rows != null)
            assessmentBankProvider('assessment-memory')
                .overrideWith((ref) async => rows),
        ],
        child: const OmegaApp(),
      ));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 500));
      final c =
          ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
      c.read(routerProvider).go('/assessment/memory');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 600));
      return c;
    }

    testWidgets('an empty bank shows the unavailable screen', (tester) async {
      await boot(tester, rows: const []);
      expect(find.byType(AssessmentUnavailable), findsOneWidget);
      expect(find.byType(BankAssessmentScreen), findsNothing);
    });

    testWidgets('too few rows for the age group shows the unavailable screen', (tester) async {
      await boot(tester,
          rows: [for (var i = 0; i < 10; i++) q('k$i', age: 'child')]);
      expect(find.byType(AssessmentUnavailable), findsOneWidget);
    });

    testWidgets('a full round from the bank records the score', (tester) async {
      final rows = [for (var i = 0; i < 8; i++) q('Question $i', answer: i % 4)];
      final c = await boot(tester, rows: rows);
      expect(find.byType(BankAssessmentScreen), findsOneWidget);
      
      await tester.tap(find.text('ابدأ التحدي'));
      await tester.pump(const Duration(milliseconds: 200));
      for (var n = 0; n < bankRoundSize; n++) {
        // find the open question's answer from its text
        final shown = rows.firstWhere(
            (r) => find.text(r.text).evaluate().isNotEmpty);
        // answer correctly on every question except the last
        final pick = n == bankRoundSize - 1 ? (shown.answer + 1) % 4 : shown.answer;
        await tester.tap(find.byKey(ValueKey('bank-opt-$pick')));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text('متابعة'));
        await tester.pump(const Duration(milliseconds: 300));
      }
      await tester.pump(const Duration(milliseconds: 3000));
      // 5 of 6 right
      expect(c.read(profileProvider).skillScores['memory'], 83);
    });

    testWidgets('a time limit that runs out counts as wrong', (tester) async {
      final rows = [for (var i = 0; i < 4; i++) q('Question $i', limit: 2)];
      await boot(tester, rows: rows);
      await tester.tap(find.text('ابدأ التحدي'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 2300));
      expect(find.text('انتهى الوقت'), findsOneWidget);
      expect(find.text('متابعة'), findsOneWidget);
    });

    testWidgets('exposure hides the story, then asks', (tester) async {
      final rows = [
        for (var i = 0; i < 4; i++)
          BankQuestion(
            kind: 'assessment-memory',
            text: 'Question $i',
            options: const ['a', 'b', 'c', 'd'],
            answer: 0,
            story: 'Remember: red key',
            exposureSeconds: 2,
            ageGroup: 'adult',
          ),
      ];
      await boot(tester, rows: rows);
      await tester.tap(find.text('ابدأ التحدي'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Remember: red key'), findsOneWidget);
      expect(find.byKey(const ValueKey('bank-opt-0')), findsNothing);
      await tester.pump(const Duration(milliseconds: 2300));
      expect(find.text('Remember: red key'), findsNothing);
      expect(find.byKey(const ValueKey('bank-opt-0')), findsOneWidget);
    });

    testWidgets('the question text stays hidden while studying', (tester) async {
      final rows = [
        for (var i = 0; i < 4; i++)
          const BankQuestion(
            kind: 'assessment-memory',
            text: 'What colour was the key?',
            options: ['a', 'b', 'c', 'd'],
            answer: 0,
            story: 'A red key lay on the table.',
            studyText: 'Look closely',
            exposureSeconds: 2,
            ageGroup: 'adult',
          ),
      ];
      await boot(tester, rows: rows);
      await tester.tap(find.text('ابدأ التحدي'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('A red key lay on the table.'), findsOneWidget);
      expect(find.text('Look closely'), findsOneWidget);
      expect(find.text('What colour was the key?'), findsNothing);
      await tester.pump(const Duration(milliseconds: 2300));
      expect(find.text('Look closely'), findsNothing);
      expect(find.text('What colour was the key?'), findsOneWidget);
    });
  });
}

const _adult =
    '{"account_type":"myself","user_name":"L","age":30,"onboarding_complete":true}';
