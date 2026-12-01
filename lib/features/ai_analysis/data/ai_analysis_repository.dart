import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/env.dart';
import '../../../core/network/supabase_client.dart';
import '../../../core/state/prefs.dart';
import '../../assessment/domain/response_log.dart';
import '../../profile/data/profile_controller.dart';
import '../../profile/data/profile_repository.dart';
import '../domain/analysis.dart';

/// Builds an [OmegaReport] for the current scores.
///
/// Order of attempts for the AI text:
///  1. Supabase Edge Function `ai-analysis` (JWT checked) -> omega-ai service.
///  2. Local mode only: `--dart-define=OMEGA_AI_URL` straight to omega-ai.
///  3. Deterministic local report (plan + comparison, no AI text).
/// A failure in 1/2 falls through to 3; the report's [AnalysisSource] says
/// which one produced it, so the UI never presents local output as AI.
class AiAnalysisRepository {
  AiAnalysisRepository(this._ref, {http.Client? httpClient})
      : _http = httpClient ?? http.Client();
  final Ref _ref;
  final http.Client _http;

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

  Future<Map<String, dynamic>?> _remote(Map<String, dynamic> payload) async {
    final client = _ref.read(supabaseProvider);
    if (client != null) {
      final res = await client.functions
          .invoke(Env.aiAnalysisFunction,
              body: {'kind': 'omega', 'payload': payload})
          .timeout(_timeout);
      return res.data is Map ? Map<String, dynamic>.from(res.data as Map) : null;
    }
    if (Env.omegaAiUrl.isNotEmpty) {
      final res = await _http
          .post(Uri.parse('${Env.omegaAiUrl}/analyze'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(payload))
          .timeout(_timeout);
      if (res.statusCode != 200) return null;
      return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    }
    return null;
  }
}

final aiAnalysisRepositoryProvider =
    Provider<AiAnalysisRepository>((ref) => AiAnalysisRepository(ref));

/// Latest report, cached in SharedPreferences. `refresh()` re-runs analysis.
class AnalysisController extends Notifier<OmegaReport?> {
  static const _key = 'omega_report_v1';

  @override
  OmegaReport? build() {
    final raw = ref.read(sharedPrefsProvider).getString(_key);
    if (raw == null) return null;
    try {
      return OmegaReport.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<OmegaReport> refresh() async {
    final p = ref.read(profileProvider);
    // Previous run's scores power the before/after comparison; empty when
    // this is the subject's first assessment.
    final prev = await ref
        .read(profileRepositoryProvider)
        .previousScores(personId: p.currentPerson?.id)
        .catchError((_) => <String, int>{});
    final r = await ref.read(aiAnalysisRepositoryProvider).analyze(
        p.skillScores,
        responses: p.skillResponses,
        previous: prev.isEmpty ? null : prev);
    state = r;
    await ref.read(sharedPrefsProvider).setString(_key, jsonEncode(r.toJson()));
    return r;
  }
}

final analysisProvider =
    NotifierProvider<AnalysisController, OmegaReport?>(AnalysisController.new);
