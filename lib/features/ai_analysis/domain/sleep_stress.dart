/// Client side model for services/sleep-stress-ai. The Omega prototype has no
/// sleep/stress screen, so nothing in the UI uses this yet; it exists so the
/// backend wiring is complete and testable.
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
  final String sleepRegularity;
  final bool caffeineAfter4pm;
  final int stressLevel; // 1..10
  final bool feelsTiredOnWaking;

  /// Field names exactly as in services/sleep-stress-ai/sample_input.json.
  /// Check the service's `sleep_regularity` accepted values before use.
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
