import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env.dart';
import '../../assessment/domain/response_log.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/analysis.dart';
import '../domain/sleep_stress.dart';
import '../../demo/data/demo_mode.dart';

/// Builds an [OmegaReport] for the current scores.
///
/// The AI text comes from the Supabase Edge Function `ai-analysis` (JWT
/// checked), which proxies the omega-ai service. There is no direct call
/// from the app to the service: a failure, or no Supabase (local mode),
/// falls back to a deterministic local report (plan + comparison, no AI
/// text). The report's [AnalysisSource] says which one produced it, so the
/// UI never presents local output as AI.
class AiAnalysisRepository {
  AiAnalysisRepository(this._ref);
  final Ref _ref;

  static const _timeout = Duration(seconds: 45);

  Map<String, dynamic> buildPayload(
          Map<String, int> s, ReactionSummary reaction) =>
      {
        'assessment_overview': 'OMEGA assessment',
        'skills': {
          for (final e in omegaSkillNames.entries) e.value: s[e.key] ?? 0,
          'Reaction Speed': reaction.score,
        },
        'reaction_metrics': {
          'reaction_time_ms': reaction.medianMs,
          'incorrect_clicks': reaction.incorrect,
        },
      };

  /// [responses] are the recorded per-question times. Without any, the
  /// service is not called (it requires a Reaction Speed score and none is
  /// invented) and the local report is returned.
  Future<OmegaReport> analyze(Map<String, int> scores,
      {Map<String, List<ResponseSample>> responses = const {},
      Map<String, int>? previous}) async {
    try {
      final reaction = ReactionSummary.from(responses);
      final json =
          reaction == null ? null : await _remote(buildPayload(scores, reaction));
      if (json != null) {
        return OmegaReport.fromService(json, scores, previous: previous);
      }
    } catch (_) {
      // fall through to the local report
    }
    return OmegaReport.local(scores, previous: previous);
  }

  /// Sleep & stress check, Edge Function only (kind "sleep_stress"). Null
  /// when Supabase is not configured or the call fails; the UI shows its
  /// unavailable state then.
  Future<SleepStressReport?> analyzeSleepStress(
      SleepStressSurvey survey) async {
    final client = _ref.read(dataClientProvider);
    if (client == null) return null;
    try {
      final res = await client.functions
          .invoke(Env.aiAnalysisFunction,
              body: {'kind': 'sleep_stress', 'payload': survey.toJson()})
          .timeout(_timeout);
      if (res.data is! Map) return null;
      return SleepStressReport.fromService(
          Map<String, dynamic>.from(res.data as Map));
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> _remote(Map<String, dynamic> payload) async {
    final client = _ref.read(dataClientProvider);
    if (client == null) return null;
    final res = await client.functions
        .invoke(Env.aiAnalysisFunction,
            body: {'kind': 'omega', 'payload': payload})
        .timeout(_timeout);
    return res.data is Map ? Map<String, dynamic>.from(res.data as Map) : null;
  }
}

final aiAnalysisRepositoryProvider =
    Provider<AiAnalysisRepository>((ref) => AiAnalysisRepository(ref));

/// Latest report, cached in SharedPreferences. `refresh()` re-runs analysis.
class AnalysisController extends Notifier<OmegaReport?> {
  static const _key = 'omega_report_v1';

  @override
  OmegaReport? build() {
    final raw = ref.read(dataPrefsProvider).getString(_key);
    if (raw == null) return null;
    try {
      return OmegaReport.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<OmegaReport> refresh() async {
    final p = ref.read(effectiveProfileProvider);
    final demo = ref.read(demoModeActiveProvider);
    // Previous run's scores power the before/after comparison; empty when
    // this is the subject's first assessment.
    final prev = demo
        ? <String, int>{}
        : await ref
            .read(profileRepositoryProvider)
            .previousScores(personId: p.currentPerson?.id)
            .catchError((_) => <String, int>{});
    final r = await ref.read(aiAnalysisRepositoryProvider).analyze(
        p.skillScores,
        responses: p.skillResponses,
        previous: prev.isEmpty ? null : prev);
    state = r;
    await ref.read(dataPrefsProvider).setString(_key, jsonEncode(r.toJson()));
    return r;
  }
}

final analysisProvider =
    NotifierProvider<AnalysisController, OmegaReport?>(AnalysisController.new);
