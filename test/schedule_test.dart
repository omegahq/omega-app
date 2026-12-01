import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/ai_analysis/domain/analysis.dart';
import 'package:omega_app/features/schedule/domain/week_schedule.dart';

void main() {
  test('defaults when plan and days are empty', () {
    final s = buildSchedule(plan: const [], trainingDays: const []);
    expect(s.days.length, 7);
    expect(s.totalSessions, 7);
    expect(s.days.where((d) => d.isRest).length, 3);
    expect(s.days.where((d) => !d.isRest).map((d) => d.key).toSet(),
        {'sun', 'tue', 'thu', 'sat'});
  });

  test('deals sessions across chosen days', () {
    final s = buildSchedule(
      plan: const [Priority(1, 'memory', 40, 3, 10), Priority(2, 'attention', 50, 2, 10)],
      trainingDays: const ['mon', 'wed'],
    );
    expect(s.totalSessions, 5);
    expect(s.totalMinutes, 50);
    expect(s.days.first.key, 'sun');
    expect(s.days.where((d) => !d.isRest).length, 2);
  });
}
