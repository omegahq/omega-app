import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/progress/domain/progress_data.dart';

SessionRow row(String skill, int accuracy, DateTime playedAt,
        {int minutes = 10, int score = 0}) =>
    SessionRow(
        skill: skill,
        score: score,
        accuracy: accuracy,
        minutes: minutes,
        playedAt: playedAt);

void main() {
  // A Wednesday.
  final now = DateTime(2026, 11, 25, 18, 0);

  test('empty input yields empty data, not fake stats', () {
    final d = computeProgress(const [], now: now);
    expect(d.totalSessions, 0);
    expect(d.streak, 0);
    expect(d.skills, isEmpty);
    expect(d.weeklyAccuracy, isEmpty);
    expect(d.history, isEmpty);
  });

  test('streak counts consecutive days ending today', () {
    final d = computeProgress([
      row('memory', 80, DateTime(2026, 11, 25, 9)),
      row('memory', 80, DateTime(2026, 11, 24, 9)),
      row('memory', 80, DateTime(2026, 11, 23, 9)),
      // gap on the 22nd
      row('memory', 80, DateTime(2026, 11, 21, 9)),
    ], now: now);
    expect(d.streak, 3);
  });

  test('streak tolerates no session yet today', () {
    final d = computeProgress([
      row('memory', 80, DateTime(2026, 11, 24, 9)),
      row('memory', 80, DateTime(2026, 11, 23, 9)),
    ], now: now);
    expect(d.streak, 2);
  });

  test('streak is zero when the last session is older than yesterday', () {
    final d = computeProgress([
      row('memory', 80, DateTime(2026, 11, 20, 9)),
    ], now: now);
    expect(d.streak, 0);
  });

  test('first and current per skill follow chronology, not input order', () {
    final d = computeProgress([
      row('memory', 90, DateTime(2026, 11, 24, 9)),
      row('memory', 60, DateTime(2026, 11, 20, 9)),
      row('attention', 70, DateTime(2026, 11, 21, 9)),
    ], now: now);
    final mem = d.skills.firstWhere((s) => s.key == 'memory');
    expect(mem.first, 60);
    expect(mem.current, 90);
    expect(mem.diff, 30);
    expect(d.avgImprove, (30 + 0) ~/ 2);
  });

  test('weekly accuracy buckets start Monday and respect the window', () {
    // Two sessions in the week of Mon Nov 16, one in the week of Mon Nov 9.
    final d = computeProgress([
      row('memory', 80, DateTime(2026, 11, 16, 9)), // Mon
      row('memory', 60, DateTime(2026, 11, 18, 9)), // Wed
      row('memory', 40, DateTime(2026, 11, 11, 9)), // Wed prev week
    ], now: now);
    expect(d.weeklyAccuracy, [40, 70]);
    // weeks: 1 keeps only the newest bucket.
    final d1 = computeProgress([
      row('memory', 80, DateTime(2026, 11, 16, 9)),
      row('memory', 60, DateTime(2026, 11, 18, 9)),
      row('memory', 40, DateTime(2026, 11, 11, 9)),
    ], weeks: 1, now: now);
    expect(d1.weeklyAccuracy, [70]);
  });

  test('history groups by day, newest first, with averages', () {
    final d = computeProgress([
      row('memory', 80, DateTime(2026, 11, 25, 9), minutes: 10),
      row('attention', 60, DateTime(2026, 11, 25, 10), minutes: 20),
      row('memory', 50, DateTime(2026, 11, 22, 9), minutes: 5),
    ], now: now);
    expect(d.history.length, 2);
    expect(d.history[0].daysAgo, 0);
    expect(d.history[0].exercises, 2);
    expect(d.history[0].minutes, 30);
    expect(d.history[0].accuracy, 70);
    expect(d.history[1].daysAgo, 3);
  });

  test('totals sum sessions and minutes', () {
    final d = computeProgress([
      row('memory', 80, DateTime(2026, 11, 25, 9), minutes: 10),
      row('attention', 60, DateTime(2026, 11, 24, 10), minutes: 20),
    ], now: now);
    expect(d.totalSessions, 2);
    expect(d.totalMinutes, 30);
  });

  test('daily accuracy: last 7 days, today last, empty days are null', () {
    final now = DateTime(2026, 12, 3, 20);
    SessionRow row(int daysAgo, int acc) => SessionRow(
        skill: 'memory',
        score: 0,
        accuracy: acc,
        minutes: 5,
        playedAt: DateTime(2026, 12, 3 - daysAgo, 9));
    final d = trailingDailyAccuracy([
      row(0, 80),
      row(0, 60), // two sessions today average to 70
      row(2, 50),
      row(6, 90), // oldest day in the window
      row(7, 10), // outside the window
    ], now: now);
    expect(d, [90, null, null, null, 50, null, 70]);
    expect(trailingDailyAccuracy(const [], now: now), everyElement(isNull));
    expect(computeProgress([row(0, 80)], now: now).dailyAccuracy.last, 80);
  });
}
