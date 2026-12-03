import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:omega_app/features/ai_analysis/data/ai_analysis_repository.dart';
import 'package:omega_app/features/ai_analysis/domain/analysis.dart';
import 'package:omega_app/features/assessment/domain/response_log.dart';
import 'package:omega_app/features/profile/data/profile_controller.dart';
import 'package:omega_app/features/profile/domain/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _scores = {
  'memory': 85,
  'attention': 60,
  'problem': 55,
  'visual': 75,
  'reasoning': 80,
};

void main() {
  test('plan picks the 3 weakest skills for Mon/Wed/Fri', () {
    final p = trainingPlan(_scores);
    expect(p.map((e) => e.skill), ['problem', 'attention', 'visual']);
    expect(p.map((e) => e.day), ['monday', 'wednesday', 'friday']);
  });

  test('ties keep skill order', () {
    final p = trainingPlan({for (final k in _scores.keys) k: 50});
    expect(p.map((e) => e.skill), ['memory', 'attention', 'problem']);
  });

  test('comparison with a previous assessment', () {
    final prev = {..._scores, 'memory': 90, 'visual': 75};
    final c = compareAssessments(_scores, prev)!;
    expect(c['memory']!.status, ChangeStatus.decreased);
    expect(c['memory']!.difference, -5);
    expect(c['visual']!.status, ChangeStatus.same);
    expect(compareAssessments(_scores, null), isNull);
  });

  test('priorities: prototype defaults and budget scaling', () {
    final p = buildPriorities(_scores);
    expect([for (final e in p) (e.sessions, e.minutes)],
        [(3, 10), (2, 10), (2, 8)]);
    // 10 min x 1 day budget: ratio < 0.5 -> sessions and minutes shrink.
    final s = buildPriorities(_scores, dailyMinutes: 10, trainingDayCount: 1);
    expect(s.first.sessions, 1);
    expect(s.first.minutes, 5);
  });

  test('reaction summary from recorded response times', () {
    expect(ReactionSummary.from({}), isNull);
    final r = ReactionSummary.from({
      'attention': const [
        ResponseSample('stroop', 700, true),
        ResponseSample('stroop', 1500, false),
      ],
      'reasoning': const [ResponseSample('pick', 4400, true)],
    })!;
    expect(r.count, 3);
    expect(r.medianMs, 1500);
    expect(r.incorrect, 1);
    expect(r.score, 90); // 6500 / 7200
    final fast = ReactionSummary.from({
      'a': const [ResponseSample('x', 300, true)]
    })!;
    expect(fast.score, 100);
    final slow = ReactionSummary.from({
      'a': const [ResponseSample('x', 20000, true)]
    })!;
    expect(slow.score, 0);
  });

  test('payload carries measured reaction data, not a placeholder', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final reaction = ReactionSummary.from({
      'a': const [ResponseSample('x', 1500, true)]
    })!;
    final payload =
        c.read(aiAnalysisRepositoryProvider).buildPayload(_scores, reaction);
    final skills = payload['skills'] as Map;
    expect(skills['Reaction Speed'], reaction.score);
    expect(payload['reaction_metrics'],
        {'reaction_time_ms': 1500, 'incorrect_clicks': 0});
  });

  test('responses survive the local profile JSON round trip', () {
    const p = ProfileState(skillScores: _scores, skillResponses: {
      'attention': [ResponseSample('stroop', 900, true)]
    });
    final back = ProfileState.fromLocalJson(
        jsonDecode(p.encode()) as Map<String, dynamic>);
    expect(back.skillResponses['attention']!.single.ms, 900);
  });

  test('service response maps to app keys; its weekly_plan is ignored', () {
    final r = OmegaReport.fromService({
      'overall_summary': 'ok',
      'skill_analysis': [
        {'skill': 'Problem Solving', 'interpretation': 'p'},
        {'skill': 'Reaction Speed', 'interpretation': 'x'},
      ],
      'tips': ['a', 'b'],
      'weekly_plan': [
        {'day': 'Monday', 'skill': 'Reaction Speed'}
      ],
    }, _scores);
    expect(r.interpretations, {'problem': 'p'});
    expect(r.plan.first.skill, 'problem');
    expect(r.hasAiText, isTrue);
    final back = OmegaReport.fromJson(r.toJson());
    expect(back.summary, 'ok');
    expect(back.tips, ['a', 'b']);
  });

  testWidgets('flow: complete -> analysis -> profile -> plan (local mode)',
      (tester) async {
    tester.view.physicalSize = const Size(750, 1624);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'omega_local_signed_in': true,
      'sleep_stress_prompt_date': SleepStressPromptGate.stamp(DateTime.now()),
    'omega_daily_checkin_date_me': SleepStressPromptGate.stamp(DateTime.now()),
      'omega_profile_v1':
          '{"account_type":"myself","user_name":"Lamia","age":30,"onboarding_complete":true,'
              '"skill_scores":{"memory":85,"attention":60,"problem":55,"visual":75,"reasoning":80}}',
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const OmegaApp(),
    ));
    await tester.pumpAndSettle();
    final c = ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
    final router = c.read(routerProvider);

    router.go('/assessment-complete');
    await tester.pump(const Duration(seconds: 3));
    expect(router.state.uri.path, '/assessment-complete');
    router.go('/ai-analysis');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(router.state.uri.path, '/cognitive-profile');
    final r = c.read(analysisProvider)!;
    expect(r.source, AnalysisSource.local);
    expect(r.plan.first.skill, 'problem');
    await tester.pump(const Duration(seconds: 3));
    expect(c.read(profileProvider).assessmentDone, isTrue);
    router.go('/personalized-plan');
    await tester.pump(const Duration(seconds: 3));
    expect(router.state.uri.path, '/personalized-plan');
    expect(tester.takeException(), isNull);
  });
}

