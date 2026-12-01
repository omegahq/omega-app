import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_client.dart';

/// Persists the weekly schedule to the `schedules` table (one row per
/// subject, upserted). The screen still computes the plan locally from the
/// profile; this keeps Supabase in sync so other devices and the parent
/// dashboard see the same plan.
class ScheduleRepository {
  ScheduleRepository(this._client);
  final SupabaseClient? _client;

  Future<void> save({
    required List<String> days,
    required List<Map<String, dynamic>> plan, // [{key, rank, sessions, minutes}]
    String? personId,
  }) async {
    final c = _client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) return;
    // The one-row-per-subject unique index is on an expression, which
    // PostgREST upsert cannot target; update the existing row or insert.
    final existing = await load(personId: personId);
    if (existing != null) {
      await c
          .from('schedules')
          .update({'days': days, 'plan': plan}).eq('id', existing['id'] as String);
    } else {
      await c.from('schedules').insert({
        'owner_id': uid,
        'person_id': personId,
        'days': days,
        'plan': plan,
      });
    }
  }

  Future<Map<String, dynamic>?> load({String? personId}) async {
    final c = _client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) return null;
    var q = c.from('schedules').select().eq('owner_id', uid);
    q = personId == null
        ? q.isFilter('person_id', null)
        : q.eq('person_id', personId);
    return q.maybeSingle();
  }
}

final scheduleRepositoryProvider =
    Provider<ScheduleRepository>((ref) => ScheduleRepository(ref.watch(supabaseProvider)));
