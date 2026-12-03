/// Progress statistics computed from exercise session rows (local
/// `omega_session_log` or the remote `exercise_sessions` table). Unlike
/// progress.html, which hardcodes sample data, every number here comes from
/// real sessions; empty input yields empty sections, not fake data.
library;

class SessionRow {
  const SessionRow({
    required this.skill,
    required this.score,
    required this.accuracy,
    required this.minutes,
    required this.playedAt,
  });
  final String skill;
  final int score, accuracy, minutes;
  final DateTime playedAt;

  static SessionRow fromJson(Map<String, dynamic> j) => SessionRow(
        skill: j['skill'] as String? ?? 'memory',
        score: (j['score'] as num?)?.toInt() ?? 0,
        accuracy: (j['accuracy'] as num?)?.toInt() ?? 0,
        minutes: (j['minutes'] as num?)?.toInt() ?? 0,
        playedAt:
            DateTime.tryParse(j['played_at'] as String? ?? '')?.toLocal() ??
                DateTime.now(),
      );
}

class SkillProgress {
  const SkillProgress(this.key, this.first, this.current);
  final String key;
  final int first, current;
  int get diff => current - first;
}

class HistoryItem {
  const HistoryItem(this.daysAgo, this.exercises, this.minutes, this.accuracy);
  final int daysAgo, exercises, minutes, accuracy;
}

class ProgressData {
  const ProgressData({
    required this.totalSessions,
    required this.totalMinutes,
    required this.streak,
    required this.avgImprove,
    required this.skills,
    required this.weeklyAccuracy,
    required this.history,
    this.dailyAccuracy = const [],
  });
  final int totalSessions, totalMinutes, streak, avgImprove;
  final List<SkillProgress> skills;

  /// Average accuracy per week, oldest first, at most [weeks] entries.
  final List<int> weeklyAccuracy;
  final List<HistoryItem> history;

  /// Average accuracy for each of the last 7 calendar days, oldest first,
  /// today last. A day with no sessions is null (a gap, not a zero).
  final List<int?> dailyAccuracy;

  static const empty = ProgressData(
    totalSessions: 0,
    totalMinutes: 0,
    streak: 0,
    avgImprove: 0,
    skills: [],
    weeklyAccuracy: [],
    history: [],
  );
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// [weeks]: chart window (4, 8, or 0 for all time).
ProgressData computeProgress(List<SessionRow> sessions,
    {int weeks = 4, DateTime? now}) {
  if (sessions.isEmpty) return ProgressData.empty;
  final n = _day(now ?? DateTime.now());
  final sorted = [...sessions]..sort((a, b) => a.playedAt.compareTo(b.playedAt));

  final totalSessions = sorted.length;
  final totalMinutes = sorted.fold<int>(0, (a, s) => a + s.minutes);

  // Streak: consecutive days with at least one session, ending today or
  // yesterday (a session planned for today should not break it).
  final days = sorted.map((s) => _day(s.playedAt)).toSet();
  var streak = 0;
  var cursor = days.contains(n) ? n : n.subtract(const Duration(days: 1));
  while (days.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  // First vs current per skill (chronological).
  final firsts = <String, int>{};
  final currents = <String, int>{};
  for (final s in sorted) {
    firsts.putIfAbsent(s.skill, () => s.accuracy);
    currents[s.skill] = s.accuracy;
  }
  final skills = [
    for (final k in firsts.keys) SkillProgress(k, firsts[k]!, currents[k]!),
  ];
  final avgImprove = skills.isEmpty
      ? 0
      : (skills.fold<int>(0, (a, s) => a + s.diff) / skills.length).round();

  // Weekly average accuracy buckets (Monday-start weeks), oldest first.
  final byWeek = <DateTime, List<int>>{};
  for (final s in sorted) {
    final d = _day(s.playedAt);
    final weekStart = d.subtract(Duration(days: d.weekday - 1));
    byWeek.putIfAbsent(weekStart, () => []).add(s.accuracy);
  }
  final weekKeys = byWeek.keys.toList()..sort();
  final selected = weeks > 0 && weekKeys.length > weeks
      ? weekKeys.sublist(weekKeys.length - weeks)
      : weekKeys;
  final weeklyAccuracy = [
    for (final w in selected)
      (byWeek[w]!.fold<int>(0, (a, v) => a + v) / byWeek[w]!.length).round(),
  ];

  // Recent days, newest first.
  final byDay = <DateTime, List<SessionRow>>{};
  for (final s in sorted) {
    byDay.putIfAbsent(_day(s.playedAt), () => []).add(s);
  }
  final dayKeysDesc = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
  final history = [
    for (final d in dayKeysDesc.take(10))
      HistoryItem(
        n.difference(d).inDays,
        byDay[d]!.length,
        byDay[d]!.fold<int>(0, (a, s) => a + s.minutes),
        (byDay[d]!.fold<int>(0, (a, s) => a + s.accuracy) / byDay[d]!.length)
            .round(),
      ),
  ];

  return ProgressData(
    totalSessions: totalSessions,
    totalMinutes: totalMinutes,
    streak: streak,
    avgImprove: avgImprove,
    skills: skills,
    weeklyAccuracy: weeklyAccuracy,
    history: history,
    dailyAccuracy: trailingDailyAccuracy(sessions, now: now),
  );
}

/// Average accuracy for each of the last [weeks] calendar weeks
/// (Monday-start, oldest first, the current week last). A week with no
/// sessions is null, so the home chart shows a gap instead of invented data.
List<int?> trailingWeeklyAccuracy(List<SessionRow> sessions,
    {int weeks = 4, DateTime? now}) {
  final n = _day(now ?? DateTime.now());
  final thisWeek = n.subtract(Duration(days: n.weekday - 1));
  final buckets = List<List<int>>.generate(weeks, (_) => []);
  for (final s in sessions) {
    final d = _day(s.playedAt);
    final ws = d.subtract(Duration(days: d.weekday - 1));
    // Whole weeks between the two Mondays (rounded to absorb DST shifts).
    final back = (thisWeek.difference(ws).inHours / (24 * 7)).round();
    if (back < 0 || back >= weeks) continue;
    buckets[weeks - 1 - back].add(s.accuracy);
  }
  return [
    for (final b in buckets)
      b.isEmpty ? null : (b.fold<int>(0, (a, v) => a + v) / b.length).round(),
  ];
}

/// Average accuracy for each of the last [days] calendar days (oldest first,
/// today last). A day with no sessions is null, so the chart shows a gap
/// instead of invented data.
List<int?> trailingDailyAccuracy(List<SessionRow> sessions,
    {int days = 7, DateTime? now}) {
  final n = _day(now ?? DateTime.now());
  final buckets = List<List<int>>.generate(days, (_) => []);
  for (final s in sessions) {
    final d = _day(s.playedAt);
    // Whole days back (rounded to absorb DST shifts).
    final back = (n.difference(d).inHours / 24).round();
    if (back < 0 || back >= days) continue;
    buckets[days - 1 - back].add(s.accuracy);
  }
  return [
    for (final b in buckets)
      b.isEmpty ? null : (b.fold<int>(0, (a, v) => a + v) / b.length).round(),
  ];
}
