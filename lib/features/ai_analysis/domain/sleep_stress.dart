/// Client side models for services/sleep-stress-ai: the survey payload and
/// the parsed report. The service's generated text (summary, issues, tips,
/// disclaimer) is English; the app shows it as-is.
library;

class SleepStressSurvey {
  const SleepStressSurvey({
    required this.sleepDurationHours,
    required this.sleepRegularity,
    required this.caffeineAfter4pm,
    required this.stressLevel,
    required this.feelsTiredOnWaking,
  });

  final double sleepDurationHours;

  /// One of the service's accepted values: "Regular", "Slightly irregular",
  /// "Irregular" (English regardless of the app's locale; the UI maps its
  /// localized labels to these).
  final String sleepRegularity;
  final bool caffeineAfter4pm;
  final int stressLevel; // 1..10
  final bool feelsTiredOnWaking;

  /// Field names exactly as in services/sleep-stress-ai/sample_input.json.
  Map<String, dynamic> toJson() => {
        'user_survey': {
          'sleep_duration_hours': sleepDurationHours,
          'sleep_regularity': sleepRegularity,
          'caffeine_after_4pm': caffeineAfter4pm,
          'stress_level_1_to_10': stressLevel,
          'feels_tired_on_waking': feelsTiredOnWaking,
        },
      };
}

/// One item of the service's suggested_supplements (name + purpose only; the
/// service never gives dosages). Populated only when the score is below 60.
class SleepStressSupplement {
  const SleepStressSupplement({required this.name, required this.purpose});
  final String name, purpose;

  Map<String, dynamic> toJson() => {'name': name, 'purpose': purpose};

  static SleepStressSupplement? fromJson(Object? j) {
    if (j is! Map) return null;
    final name = j['name'], purpose = j['purpose'];
    if (name is! String || purpose is! String) return null;
    return SleepStressSupplement(name: name, purpose: purpose);
  }
}

/// Parsed response of POST /api/sleep-stress/analyze. Parsing is tolerant:
/// missing or mistyped fields fall back to empty values so a partial
/// response still renders.
class SleepStressReport {
  const SleepStressReport({
    required this.score,
    required this.statusCategory,
    required this.overallSummary,
    required this.habitIssues,
    required this.recommendations,
    required this.supplements,
    required this.medicalDisclaimer,
  });

  /// 0..100.
  final int score;

  /// One of the service's three categories, or an unrecognized string shown
  /// as-is. The screen maps the known values to localized labels.
  final String statusCategory;
  final String overallSummary;
  final List<String> habitIssues;
  final List<String> recommendations;
  final List<SleepStressSupplement> supplements;
  final String medicalDisclaimer;

  static List<String> _strings(Object? j) =>
      j is List ? [for (final e in j) if (e is String) e] : const [];

  factory SleepStressReport.fromService(Map<String, dynamic> j) =>
      SleepStressReport(
        score: j['score'] is num
            ? (j['score'] as num).round().clamp(0, 100).toInt()
            : 0,
        statusCategory: j['status_category'] is String
            ? j['status_category'] as String
            : '',
        overallSummary: j['overall_summary'] is String
            ? j['overall_summary'] as String
            : '',
        habitIssues: _strings(j['identified_habit_issues']),
        recommendations: _strings(j['daily_recommendations']),
        supplements: j['suggested_supplements'] is List
            ? (j['suggested_supplements'] as List)
                .map(SleepStressSupplement.fromJson)
                .whereType<SleepStressSupplement>()
                .toList()
            : const [],
        medicalDisclaimer: j['medical_disclaimer'] is String
            ? j['medical_disclaimer'] as String
            : '',
      );

  Map<String, dynamic> toJson() => {
        'score': score,
        'status_category': statusCategory,
        'overall_summary': overallSummary,
        'identified_habit_issues': habitIssues,
        'daily_recommendations': recommendations,
        'suggested_supplements': supplements.isEmpty
            ? null
            : [for (final s in supplements) s.toJson()],
        'medical_disclaimer': medicalDisclaimer,
      };

  /// Cache round trip; same shape as the service response.
  factory SleepStressReport.fromJson(Map<String, dynamic> j) =>
      SleepStressReport.fromService(j);
}
