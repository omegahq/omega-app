/// Port of `buildSchedule()` in weekly-schedule.html.
library;

import '../../ai_analysis/domain/analysis.dart';
import '../../onboarding/presentation/widgets/setup_widgets.dart' show dayKeys;

class SessionSlot {
  const SessionSlot(this.skill, this.minutes);
  final String skill;
  final int minutes;
}

class DayPlan {
  const DayPlan(this.key, this.index, this.sessions);
  final String key; // sun..sat
  final int index; // 0 = Sunday
  final List<SessionSlot> sessions;
  bool get isRest => sessions.isEmpty;
  int get minutes => sessions.fold(0, (a, s) => a + s.minutes);
}

class WeekSchedule {
  const WeekSchedule(this.days, this.totalSessions, this.totalMinutes);
  final List<DayPlan> days;
  final int totalSessions, totalMinutes;
}

/// Sessions are dealt round-robin onto the sorted training days. With no
/// plan the prototype falls back to memory/attention/problem 3x10, 2x10, 2x8;
/// with no days to sun/tue/thu/sat.
WeekSchedule buildSchedule({
  required List<Priority> plan,
  required List<String> trainingDays,
}) {
  final p = plan.isEmpty
      ? const [
          Priority(1, 'memory', 0, 3, 10),
          Priority(2, 'attention', 0, 2, 10),
          Priority(3, 'problem', 0, 2, 8),
        ]
      : plan;
  final days = trainingDays.isEmpty
      ? const ['sun', 'tue', 'thu', 'sat']
      : trainingDays.where(dayKeys.contains).toList();
  final sorted = [...days]
    ..sort((a, b) => dayKeys.indexOf(a).compareTo(dayKeys.indexOf(b)));
  final all = <SessionSlot>[
    for (final e in p)
      for (var i = 0; i < e.sessions; i++) SessionSlot(e.skill, e.minutes),
  ];
  final perDay = {for (final d in sorted) d: <SessionSlot>[]};
  if (sorted.isNotEmpty) {
    for (var i = 0; i < all.length; i++) {
      perDay[sorted[i % sorted.length]]!.add(all[i]);
    }
  }
  return WeekSchedule(
    [
      for (var i = 0; i < dayKeys.length; i++)
        DayPlan(dayKeys[i], i, perDay[dayKeys[i]] ?? const []),
    ],
    all.length,
    all.fold(0, (a, s) => a + s.minutes),
  );
}
