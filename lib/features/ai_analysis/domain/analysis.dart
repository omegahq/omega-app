/// Deterministic part of the OMEGA analysis, ported from
/// services/omega-ai/omega_ai.py (training plan + previous comparison).
/// Only the five skills the app actually measures are used.
library;

import '../../assessment/domain/response_log.dart';
import '../../profile/domain/models.dart';

/// App skill key -> skill name used by the OMEGA-AI service.
const omegaSkillNames = {
  'memory': 'Memory',
  'problem': 'Problem Solving',
  'visual': 'Visual Skills',
  'attention': 'Attention',
  'reasoning': 'Reasoning',
};

/// Reaction Speed, the sixth score OMEGA-AI requires. It comes from the
/// per-question response times recorded by the assessments
/// (`ResponseRecorder`): fireflies / conveyor taps (spawn to tap), Stroop,
/// reasoning, matrix, mirror, chest and reach answers.
///
/// HEURISTIC: the median of all samples is mapped linearly, 100 at
/// [fastMs] or faster down to 0 at [slowMs] or slower. These two constants
/// are my choice, not from the OMEGA-AI repo or the prototype; tune them here.
class ReactionSummary {
  const ReactionSummary(
      {required this.count,
      required this.medianMs,
      required this.meanMs,
      required this.incorrect});

  static const fastMs = 800;
  static const slowMs = 8000;

  final int count, medianMs, meanMs, incorrect;

  int get score =>
      (100 * (slowMs - medianMs) / (slowMs - fastMs)).round().clamp(0, 100);

  /// Null when no timing was recorded (e.g. results saved before timing).
  static ReactionSummary? from(Map<String, List<ResponseSample>> bySkill) {
    final all = [for (final l in bySkill.values) ...l];
    if (all.isEmpty) return null;
    final ms = all.map((e) => e.ms).toList()..sort();
    final mid = ms.length ~/ 2;
    final median =
        ms.length.isOdd ? ms[mid] : ((ms[mid - 1] + ms[mid]) / 2).round();
    return ReactionSummary(
      count: ms.length,
      medianMs: median,
      meanMs: (ms.reduce((a, b) => a + b) / ms.length).round(),
      incorrect: all.where((e) => !e.correct).length,
    );
  }
}

const trainingDays = ['monday', 'wednesday', 'friday'];

class PlanEntry {
  const PlanEntry(this.day, this.skill);
  final String day; // monday | wednesday | friday
  final String skill; // app skill key
}

/// The three weakest skills mapped to Mon/Wed/Fri (ties keep [skillKeys]
/// order), as in `generate_training_plan`.
List<PlanEntry> trainingPlan(Map<String, int> scores) {
  final sorted = [...skillKeys]..sort((a, b) {
      final c = (scores[a] ?? 0).compareTo(scores[b] ?? 0);
      return c != 0 ? c : skillKeys.indexOf(a).compareTo(skillKeys.indexOf(b));
    });
  return [
    for (var i = 0; i < 3; i++) PlanEntry(trainingDays[i], sorted[i]),
  ];
}

enum ChangeStatus { improved, decreased, same }

class SkillChange {
  const SkillChange(this.previous, this.current);
  final int previous, current;
  int get difference => current - previous;
  ChangeStatus get status => difference > 0
      ? ChangeStatus.improved
      : difference < 0
          ? ChangeStatus.decreased
          : ChangeStatus.same;
}

Map<String, SkillChange>? compareAssessments(
    Map<String, int> current, Map<String, int>? previous) {
  if (previous == null || !skillKeys.every(previous.containsKey)) return null;
  return {
    for (final k in skillKeys) k: SkillChange(previous[k]!, current[k] ?? 0),
  };
}

/// Overall score = mean of the five skills.
int overallScore(Map<String, int> s) => skillKeys.isEmpty
    ? 0
    : (skillKeys.fold<int>(0, (a, k) => a + (s[k] ?? 0)) / skillKeys.length)
        .round();

/// Where the text of a report came from.
enum AnalysisSource { service, local }

class OmegaReport {
  const OmegaReport({
    required this.scores,
    required this.plan,
    required this.source,
    this.summary,
    this.interpretations = const {},
    this.tips = const [],
    this.changes,
    this.disclaimer,
  });

  final Map<String, int> scores;
  final List<PlanEntry> plan;
  final AnalysisSource source;

  /// AI text. Null / empty when [source] is local (no service reachable).
  final String? summary;
  final Map<String, String> interpretations; // by app skill key
  final List<String> tips;
  final Map<String, SkillChange>? changes;
  final String? disclaimer;

  bool get hasAiText => source == AnalysisSource.service;

  Map<String, dynamic> toJson() => {
        'scores': scores,
        'source': source.name,
        'summary': summary,
        'interpretations': interpretations,
        'tips': tips,
        'disclaimer': disclaimer,
      };

  /// [plan] and [changes] are always recomputed from [scores].
  factory OmegaReport.fromJson(Map<String, dynamic> j,
      {Map<String, int>? previous}) {
    final scores = {
      for (final e in (j['scores'] as Map).entries)
        e.key as String: (e.value as num).toInt(),
    };
    return OmegaReport(
      scores: scores,
      plan: trainingPlan(scores),
      source: j['source'] == 'service'
          ? AnalysisSource.service
          : AnalysisSource.local,
      summary: j['summary'] as String?,
      interpretations:
          ((j['interpretations'] as Map?) ?? const {}).cast<String, String>(),
      tips: ((j['tips'] as List?) ?? const []).cast<String>(),
      changes: compareAssessments(scores, previous),
      disclaimer: j['disclaimer'] as String?,
    );
  }

  /// Builds a report from an OMEGA-AI `/analyze` response. The service's own
  /// weekly_plan is ignored: it ranks six skills including the placeholder.
  factory OmegaReport.fromService(
      Map<String, dynamic> j, Map<String, int> scores,
      {Map<String, int>? previous}) {
    final byName = {for (final e in omegaSkillNames.entries) e.value: e.key};
    final interp = <String, String>{};
    for (final it in (j['skill_analysis'] as List? ?? const [])) {
      final key = byName[(it as Map)['skill']];
      if (key != null && it['interpretation'] is String) {
        interp[key] = it['interpretation'] as String;
      }
    }
    return OmegaReport(
      scores: scores,
      plan: trainingPlan(scores),
      source: AnalysisSource.service,
      summary: j['overall_summary'] as String?,
      interpretations: interp,
      tips: ((j['tips'] as List?) ?? const []).map((e) => '$e').toList(),
      changes: compareAssessments(scores, previous),
      disclaimer: j['disclaimer'] as String?,
    );
  }

  factory OmegaReport.local(Map<String, int> scores,
          {Map<String, int>? previous}) =>
      OmegaReport(
        scores: scores,
        plan: trainingPlan(scores),
        source: AnalysisSource.local,
        changes: compareAssessments(scores, previous),
      );
}

class Priority {
  const Priority(this.rank, this.skill, this.score, this.sessions, this.minutes);
  final int rank, score, sessions, minutes;
  final String skill;
}

/// Port of `buildPlan()` in personalized-plan.html: the three lowest skills,
/// 3x10, 2x10, 2x8 per week, scaled down when it exceeds
/// dailyMinutes x trainingDays (prototype defaults: 60 min, 5 days).
List<Priority> buildPriorities(Map<String, int> scores,
    {int? dailyMinutes, int trainingDayCount = 0}) {
  final sorted = [...skillKeys]..sort((a, b) =>
      (scores[a] ?? 0).compareTo(scores[b] ?? 0)); // List.sort is not stable
  // Keep prototype (stable) order for ties.
  final idx = {for (var i = 0; i < skillKeys.length; i++) skillKeys[i]: i};
  sorted.sort((a, b) {
    final c = (scores[a] ?? 0).compareTo(scores[b] ?? 0);
    return c != 0 ? c : idx[a]!.compareTo(idx[b]!);
  });
  const base = [(3, 10), (2, 10), (2, 8)];
  final sessions = [for (final b in base) b.$1];
  final minutes = [for (final b in base) b.$2];
  final avail = (dailyMinutes == null || dailyMinutes <= 0) ? 60 : dailyMinutes;
  final days = trainingDayCount > 0 ? trainingDayCount : 5;
  final budget = avail * days;
  var total = 0;
  for (var i = 0; i < 3; i++) {
    total += sessions[i] * minutes[i];
  }
  if (budget > 0 && total > budget) {
    final ratio = budget / total;
    for (var i = 0; i < 3; i++) {
      if (ratio < 0.75) {
        sessions[i] = (sessions[i] * ratio).round().clamp(1, 99);
      }
      if (ratio < 0.5) {
        minutes[i] = ((minutes[i] * ratio / 5).round() * 5).clamp(5, 999);
      }
    }
  }
  return [
    for (var i = 0; i < 3; i++)
      Priority(i + 1, sorted[i], scores[sorted[i]] ?? 0, sessions[i], minutes[i]),
  ];
}
