import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/state/prefs.dart';

/// One entry in today's workout queue (port of the items stored in
/// `omega_workout_queue` by exercise-instructions.html).
class WorkoutItem {
  const WorkoutItem({
    required this.key,
    required this.minutes,
    required this.rank,
    this.done = false,
  });
  final String key;
  final int minutes;
  final int rank;
  final bool done;

  WorkoutItem copy({bool? done}) => WorkoutItem(
      key: key, minutes: minutes, rank: rank, done: done ?? this.done);

  Map<String, dynamic> toJson() =>
      {'key': key, 'minutes': minutes, 'rank': rank, 'done': done};

  static WorkoutItem fromJson(Map<String, dynamic> j) => WorkoutItem(
        key: j['key'] as String? ?? 'memory',
        minutes: (j['minutes'] as num?)?.toInt() ?? 10,
        rank: (j['rank'] as num?)?.toInt() ?? 99,
        done: j['done'] == true,
      );
}

/// Port of `getQueue()` / `buildFreshQueue()` from exercise-instructions.html.
/// The prototype can also read `omega_personalized_plan` (written by
/// personalized-plan.html); the Flutter app keeps the plan in the profile
/// provider, so the personalized plan is passed in as [plan] and the same
/// top-3 / rank ordering is applied.
class WorkoutQueueStore {
  WorkoutQueueStore(this._prefs);
  final SharedPreferences _prefs;

  static const _queueKey = 'omega_workout_queue';
  static const _dateKey = 'omega_workout_date';
  static const _idxKey = 'omega_current_exercise_idx';

  static const defaultPlan = [
    (key: 'memory', rank: 1, sessions: 2, minutes: 10),
    (key: 'attention', rank: 2, sessions: 2, minutes: 10),
    (key: 'problem', rank: 3, sessions: 1, minutes: 8),
  ];

  String _today() {
    final n = DateTime.now();
    return '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
  }

  /// [plan]: (key, rank, minutes) triples, e.g. from buildPriorities(); when
  /// empty the prototype's default plan is used.
  List<WorkoutItem> getQueue(List<({String key, int rank, int minutes})> plan) {
    final savedDate = _prefs.getString(_dateKey);
    final raw = _prefs.getString(_queueKey);
    if (raw != null && savedDate == _today()) {
      try {
        final list = (jsonDecode(raw) as List)
            .map((e) => WorkoutItem.fromJson(e as Map<String, dynamic>))
            .toList();
        if (list.isNotEmpty) return list;
      } catch (_) {}
    }
    return _buildFresh(plan);
  }

  List<WorkoutItem> _buildFresh(
      List<({String key, int rank, int minutes})> plan) {
    var src = plan;
    if (src.isEmpty) {
      src = [
        for (final p in defaultPlan)
          (key: p.key, rank: p.rank, minutes: p.minutes),
      ];
    }
    final sorted = [...src]..sort((a, b) => a.rank.compareTo(b.rank));
    final items = <WorkoutItem>[
      for (var i = 0; i < sorted.length && i < 3; i++)
        WorkoutItem(
            key: sorted[i].key,
            minutes: sorted[i].minutes,
            rank: sorted[i].rank),
    ];
    saveQueue(items);
    return items;
  }

  void saveQueue(List<WorkoutItem> items) {
    _prefs.setString(
        _queueKey, jsonEncode([for (final i in items) i.toJson()]));
    _prefs.setString(_dateKey, _today());
  }

  int get currentIndex {
    final v = _prefs.getInt(_idxKey);
    return v ?? 0;
  }

  set currentIndex(int v) => _prefs.setInt(_idxKey, v);
}

final workoutQueueStoreProvider = Provider<WorkoutQueueStore>(
    (ref) => WorkoutQueueStore(ref.read(sharedPrefsProvider)));

/// A single round outcome, appended to `omega_history_<skill>` exactly like
/// the prototype's saveRoundResult() (last 20 days kept).
class RoundResult {
  const RoundResult({
    required this.round,
    required this.targets,
    required this.correct,
    required this.wrong,
    required this.success,
  });
  final int round, targets, correct, wrong;
  final bool success;

  Map<String, dynamic> toJson() => {
        'round': round,
        'targets': targets,
        'correct': correct,
        'wrong': wrong,
        'success': success,
      };
}

/// Ports of the prototype's localStorage helpers around
/// `omega_history_<key>` and `omega_<key>_result`.
class ExerciseHistoryStore {
  ExerciseHistoryStore(this._prefs);
  final SharedPreferences _prefs;

  static const _maxDays = 20;

  String _today() {
    final n = DateTime.now();
    return '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
  }

  List<Map<String, dynamic>> _history(String key) {
    try {
      final raw = _prefs.getString('omega_history_$key');
      if (raw == null) return [];
      return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  void saveRoundResult(String key, RoundResult r) {
    var history = _history(key);
    final today = _today();
    if (history.isNotEmpty && history.last['date'] == today) {
      (history.last['rounds'] as List).add(r.toJson());
    } else {
      history.add({
        'date': today,
        'rounds': [r.toJson()],
      });
    }
    if (history.length > _maxDays) {
      history = history.sublist(history.length - _maxDays);
    }
    _prefs.setString('omega_history_$key', jsonEncode(history));
  }

  /// Port of getLastSessionScore(): accuracy of the most recent day (not
  /// today) that has rounds; null when there is no record.
  int? lastSessionScore(String key) {
    final history = _history(key);
    final today = _today();
    for (var i = history.length - 1; i >= 0; i--) {
      if (history[i]['date'] == today) continue;
      final rounds = (history[i]['rounds'] as List?) ?? const [];
      if (rounds.isEmpty) continue;
      final ok = rounds.whereType<Map>().where((r) => r['success'] == true).length;
      return (ok / rounds.length * 100).round();
    }
    return null;
  }

  /// Port of saveExerciseResult(): stores the per-skill accuracy/score used
  /// by session-complete.
  void saveExerciseResult(String key, int accuracy, int score) {
    Map<String, dynamic> existing = {};
    try {
      final raw = _prefs.getString('omega_${key}_result');
      if (raw != null) existing = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {}
    existing['accuracy'] = accuracy;
    existing['lastScore'] = score;
    _prefs.setString('omega_${key}_result', jsonEncode(existing));
    _prefs.setString(
      'omega_last_exercise_result',
      jsonEncode({
        'score': score,
        'accuracy': accuracy,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      }),
    );
  }

  /// Local session log (`omega_session_log`): every finished exercise, newest
  /// last, capped at 200. The offline source for the progress screen; the
  /// same rows sync to the exercise_sessions table.
  void saveSessionLog({
    required String skill,
    required int score,
    required int accuracy,
    required int minutes,
    String? personId,
    DateTime? playedAt,
  }) {
    List<Map<String, dynamic>> log = sessionLog();
    log.add({
      'skill': skill,
      'score': score,
      'accuracy': accuracy,
      'minutes': minutes,
      if (personId != null) 'person_id': personId,
      'played_at':
          (playedAt ?? DateTime.now()).toIso8601String(),
    });
    if (log.length > 200) log = log.sublist(log.length - 200);
    _prefs.setString('omega_session_log', jsonEncode(log));
  }

  List<Map<String, dynamic>> sessionLog({String? personId}) {
    try {
      final raw = _prefs.getString('omega_session_log');
      if (raw == null) return [];
      final all = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      return [
        for (final r in all)
          if ((r['person_id'] as String?) == personId) r,
      ];
    } catch (_) {
      return [];
    }
  }

  /// Accuracy recorded for a skill by the latest finished exercise.
  int skillAccuracy(String key) {
    try {
      final raw = _prefs.getString('omega_${key}_result');
      if (raw == null) return 0;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return (j['accuracy'] as num?)?.toInt() ?? 0;
    } catch (_) {
      return 0;
    }
  }
}

final exerciseHistoryStoreProvider = Provider<ExerciseHistoryStore>(
    (ref) => ExerciseHistoryStore(ref.read(sharedPrefsProvider)));
