import '../../exercise/domain/exercise_models.dart';
import '../../progress/domain/progress_data.dart';
import 'demo_prefs.dart';

/// Static sample data for demo mode (admin only). Where the prototype has a
/// fixed value it is used as is (progress.html: 15 sessions, 7-day streak,
/// 8 minutes per session, weekly [45, 58, 70, 82] and the five history
/// rows). Where the prototype generates random numbers, the values below
/// are fixed picks made for the app, not prototype values.

/// progress.html loadProgressData(): totalSessions 15, streak 7, minutes
/// totalSessions * 8, weekly [45, 58, 70, 82].
const demoWeeklyAccuracy = [45, 58, 70, 82];

/// progress.html `history`: daysAgo, exercises, minutes, accuracy.
const demoHistory = [
  HistoryItem(0, 3, 24, 82),
  HistoryItem(1, 2, 16, 75),
  HistoryItem(3, 3, 22, 68),
  HistoryItem(5, 2, 14, 71),
  HistoryItem(7, 3, 20, 65),
];

/// First and current accuracy per skill. NOT from the prototype (it draws
/// random values between 55 and 85 each load); fixed here.
const demoSkills = [
  SkillProgress('memory', 60, 82),
  SkillProgress('attention', 58, 75),
  SkillProgress('problem', 50, 68),
  SkillProgress('visual', 55, 72),
  SkillProgress('reasoning', 45, 64),
];

Map<String, int> get demoSkillScores => {
      for (final s in demoSkills) s.key: s.current,
    };

ProgressData demoProgressData() {
  // 15 sessions * 8 min = 120, as in the prototype.
  var avg = 0;
  for (final s in demoSkills) {
    avg += s.diff;
  }
  return ProgressData(
    totalSessions: 15,
    totalMinutes: 120,
    streak: 7,
    avgImprove: (avg / demoSkills.length).round(),
    skills: demoSkills,
    weeklyAccuracy: demoWeeklyAccuracy,
    history: demoHistory,
    dailyAccuracy: demoDailyAccuracy(),
  );
}

/// The last 7 days (oldest first) from the prototype history rows; days the
/// history does not mention are gaps.
List<int?> demoDailyAccuracy() => [
      for (var back = 6; back >= 0; back--)
        demoHistory
            .where((h) => h.daysAgo == back)
            .map((h) => h.accuracy)
            .firstOrNull,
    ];

/// Session rows behind the history list, for screens that compute from
/// sessions (parent dashboard).
List<SessionRow> demoSessionRows({DateTime? now}) {
  final n = now ?? DateTime.now();
  const order = ['memory', 'attention', 'problem', 'visual', 'reasoning'];
  final rows = <SessionRow>[];
  var k = 0;
  for (final h in demoHistory) {
    final day = DateTime(n.year, n.month, n.day - h.daysAgo, 10);
    var left = h.minutes;
    for (var i = 0; i < h.exercises; i++) {
      final m = (left / (h.exercises - i)).round();
      left -= m;
      rows.add(SessionRow(
        skill: order[k++ % order.length],
        score: h.accuracy * 10,
        accuracy: h.accuracy,
        minutes: m,
        playedAt: day.add(Duration(minutes: i * 20)),
      ));
    }
  }
  return rows;
}

/// A fresh in-memory store seeded with the sample data.
DemoPrefs seededDemoPrefs() {
  final prefs = DemoPrefs();
  final history = ExerciseHistoryStore(prefs);
  for (final r in demoSessionRows()) {
    history.saveSessionLog(
        skill: r.skill,
        score: r.score,
        accuracy: r.accuracy,
        minutes: r.minutes,
        playedAt: r.playedAt);
  }
  for (final s in demoSkills) {
    history.saveExerciseResult(s.key, s.current, s.current * 10);
  }
  // The weekly plan is shown unlocked in demo mode.
  prefs.setBool('omega_weekly_plan_purchased', true);
  return prefs;
}
