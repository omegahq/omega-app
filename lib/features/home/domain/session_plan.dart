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

/// 1..5 from an accuracy percentage (approximation of the prototype's
/// per-skill level; the real rule lives in the assessment-result JSON).
int levelFromAccuracy(int accuracy) => (accuracy ~/ 20 + 1).clamp(1, 5);

List<String> daysFor(ProfileState s) =>
    s.currentPerson?.days.isNotEmpty == true ? s.currentPerson!.days : s.days;
