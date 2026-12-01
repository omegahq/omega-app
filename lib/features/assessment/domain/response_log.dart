/// Per-question response times of the assessments (the Reaction Speed source).
library;

class ResponseSample {
  const ResponseSample(this.game, this.ms, this.correct);

  /// Short game id, e.g. 'stroop', 'fireflies', 'analogy'.
  final String game;

  /// Milliseconds from the question / target appearing to the user's answer.
  final int ms;
  final bool correct;

  Map<String, dynamic> toJson() => {'g': game, 'ms': ms, 'ok': correct};

  factory ResponseSample.fromJson(Map<String, dynamic> j) => ResponseSample(
      j['g'] as String, (j['ms'] as num).toInt(), (j['ok'] as bool?) ?? false);
}

/// Collects samples while an assessment runs. A skill screen clears its entry
/// when it opens and hands `take(skill)` to `recordSkill` when it finishes.
/// (Static on purpose: the game widgets are plain StatefulWidgets without a
/// Riverpod ref.)
class ResponseRecorder {
  ResponseRecorder._();
  static final instance = ResponseRecorder._();

  final _samples = <String, List<ResponseSample>>{};

  void clear(String skill) => _samples.remove(skill);

  void add(String skill, String game, int ms, bool correct) {
    if (ms < 0) return;
    (_samples[skill] ??= []).add(ResponseSample(game, ms, correct));
  }

  List<ResponseSample> take(String skill) =>
      List.unmodifiable(_samples.remove(skill) ?? const []);
}

/// Restarts at every question: `lap()` returns the ms since the last lap.
class QuestionClock {
  final _sw = Stopwatch()..start();
  int lap() {
    final ms = _sw.elapsedMilliseconds;
    _sw
      ..reset()
      ..start();
    return ms;
  }
}
