import '../../profile/domain/models.dart';

class PlannedSession {
  const PlannedSession(this.skill, this.minutes);
  final String skill;
  final int minutes;
}

const _dayOrder = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];

/// Port of `getTodaySessions()` from home.html: the default plan is spread
/// round-robin over the training days; returns today's slice.
///
/// NOTE: the prototype can also read a per-person `omega_personalized_plan`
/// (built by personalized-plan.html, not ported); until that exists the
/// default plan is always used.
List<PlannedSession> todaySessions({
  required List<String> trainingDays,
  DateTime? now,
}) {
  const plan = [
    (skill: 'memory', sessions: 3, minutes: 10),
    (skill: 'attention', sessions: 2, minutes: 10),
    (skill: 'problem', sessions: 2, minutes: 8),
  ];
  final days = (trainingDays.isEmpty ? _dayOrder : trainingDays).toList()
    ..sort((a, b) => _dayOrder.indexOf(a) - _dayOrder.indexOf(b));

  final all = <PlannedSession>[
    for (final p in plan)
      for (var i = 0; i < p.sessions; i++) PlannedSession(p.skill, p.minutes),
  ];
  final byDay = {for (final d in days) d: <PlannedSession>[]};
  for (var i = 0; i < all.length; i++) {
    byDay[days[i % days.length]]!.add(all[i]);
  }
  final today = _dayOrder[(now ?? DateTime.now()).weekday % 7];
  return byDay[today] ?? const [];
}

/// 1..5 from an accuracy percentage. Same cut-offs as the prototype's
/// getLevel() fallback in home.html (>=85 expert, >=70, >=50, >=30, else 1).
int levelFromAccuracy(int accuracy) {
  if (accuracy >= 85) return 5;
  if (accuracy >= 70) return 4;
  if (accuracy >= 50) return 3;
  if (accuracy >= 30) return 2;
  return 1;
}

List<String> daysFor(ProfileState s) =>
    s.currentPerson?.days.isNotEmpty == true ? s.currentPerson!.days : s.days;
