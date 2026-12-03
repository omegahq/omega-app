import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/prefs.dart';
import '../../ai_analysis/data/sleep_stress_controller.dart'
    show SleepStressPromptGate;

/// One answer of the daily check-in: low, mid or high (prototype
/// checkinState values). Null means the question was skipped.
enum CheckinLevel { low, mid, high }

class DailyContext {
  const DailyContext({this.sleep, this.stress, this.energy});
  final CheckinLevel? sleep, stress, energy;

  bool get isEmpty => sleep == null && stress == null && energy == null;

  DailyContext copy({CheckinLevel? sleep, CheckinLevel? stress, CheckinLevel? energy}) => DailyContext(
        sleep: sleep ?? this.sleep,
        stress: stress ?? this.stress,
        energy: energy ?? this.energy,
      );

  Map<String, dynamic> toJson() => {
        'sleep': sleep?.name,
        'stress': stress?.name,
        'energy': energy?.name,
      };

  static CheckinLevel? _lv(Object? v) {
    for (final l in CheckinLevel.values) {
      if (l.name == v) return l;
    }
    return null;
  }

  factory DailyContext.fromJson(Map<String, dynamic> j) => DailyContext(
        sleep: _lv(j['sleep']),
        stress: _lv(j['stress']),
        energy: _lv(j['energy']),
      );
}

/// Prototype omega_daily_checkin_date / omega_daily_context, both keyed per
/// person ('me' for the owner). The date is stored when the sheet opens, so
/// a skip still counts as asked today. The answers are only stored on this
/// device; nothing reads them yet (the prototype does not either).
class DailyCheckin {
  DailyCheckin(this._ref);
  final Ref _ref;

  static String dateKey(String person) => 'omega_daily_checkin_date_$person';
  static String contextKey(String person) => 'omega_daily_context_$person';

  bool due(String person, DateTime now) =>
      _ref.read(sharedPrefsProvider).getString(dateKey(person)) !=
      SleepStressPromptGate.stamp(now);

  Future<void> markShown(String person, DateTime now) => _ref
      .read(sharedPrefsProvider)
      .setString(dateKey(person), SleepStressPromptGate.stamp(now));

  Future<void> save(String person, DailyContext c) => _ref
      .read(sharedPrefsProvider)
      .setString(contextKey(person), jsonEncode(c.toJson()));

  DailyContext? load(String person) {
    final raw = _ref.read(sharedPrefsProvider).getString(contextKey(person));
    if (raw == null) return null;
    try {
      return DailyContext.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

final dailyCheckinProvider = Provider<DailyCheckin>(DailyCheckin.new);
