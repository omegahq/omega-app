import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_client.dart';

/// Syncs finished exercise sessions to the `exercise_sessions` table
/// (migration 20261201000001). Local prefs stay the fast cache; Supabase is
/// the cross-device history that progress and the parent dashboard read.
class ExerciseSessionsRepository {
  ExerciseSessionsRepository(this._client);
  final SupabaseClient? _client;

  bool get configured => _client?.auth.currentUser != null;

  Future<void> saveSession({
    required String skill,
    required int score,
    required int accuracy,
    int minutes = 0,
    String? personId,
    List<Map<String, dynamic>> rounds = const [],
    DateTime? playedAt,
  }) async {
    final c = _client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) return;
    await c.from('exercise_sessions').insert({
      'owner_id': uid,
      'person_id': personId,
      'skill': skill,
      'score': score,
      'accuracy': accuracy,
      'minutes': minutes,
      'rounds': rounds,
      if (playedAt != null) 'played_at': playedAt.toIso8601String(),
    });
  }

  /// All sessions for the subject, newest first (progress / dashboard).
  Future<List<Map<String, dynamic>>> listSessions({String? personId}) async {
    final c = _client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) return const [];
    var q = c
        .from('exercise_sessions')
        .select('skill, score, accuracy, minutes, played_at')
        .eq('owner_id', uid);
    q = personId == null
        ? q.isFilter('person_id', null)
        : q.eq('person_id', personId);
    final rows = await q.order('played_at', ascending: false).limit(500);
    return List<Map<String, dynamic>>.from(rows);
  }

  /// Latest accuracy per skill for the subject (newest session wins).
  Future<Map<String, int>> latestAccuracies({String? personId}) async {
    final c = _client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) return const {};
    var q = c
        .from('exercise_sessions')
        .select('skill, accuracy, played_at')
        .eq('owner_id', uid);
    q = personId == null
        ? q.isFilter('person_id', null)
        : q.eq('person_id', personId);
    final rows = await q.order('played_at', ascending: false);
    final out = <String, int>{};
    for (final r in rows) {
      out.putIfAbsent(
          r['skill'] as String, () => (r['accuracy'] as num).toInt());
    }
    return out;
  }
}

final exerciseSessionsRepositoryProvider =
    Provider<ExerciseSessionsRepository>(
        (ref) => ExerciseSessionsRepository(ref.watch(supabaseProvider)));
