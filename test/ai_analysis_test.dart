import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/features/ai_analysis/data/ai_analysis_repository.dart';
import 'package:omega_app/features/ai_analysis/domain/analysis.dart';
import 'package:omega_app/features/profile/data/profile_controller.dart';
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

  test('service payload has the six required names; Reaction Speed is the '
      'attention placeholder', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final payload = AiAnalysisRepository(_Ref(c)).buildPayload(_scores);
    final skills = payload['skills'] as Map;
    expect(skills.keys, containsAll([
      'Memory', 'Problem Solving', 'Visual Skills', 'Attention', 'Reasoning',
      'Reaction Speed'
    ]));
    expect(skills['Reaction Speed'], 60);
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

class _Ref implements Ref {
  _Ref(this.c);
  final ProviderContainer c;
  @override
  T read<T>(ProviderListenable<T> p) => c.read(p);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}
