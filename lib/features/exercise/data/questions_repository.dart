import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/supabase_client.dart';

/// Admin-managed question bank (`questions` table, migration
/// 20261201000001). Everyone reads active rows; only admins write (RLS).
/// Callers fall back to the ported built-in content when a kind has no
/// remote rows.
class QuestionsRepository {
  QuestionsRepository(this._client);
  final SupabaseClient? _client;

  Future<List<Map<String, dynamic>>> active(String kind) async {
    final c = _client;
    if (c == null) return const [];
    try {
      final rows = await c
          .from('questions')
          .select('payload')
          .eq('kind', kind)
          .eq('active', true)
          .order('created_at');
      return [
        for (final r in rows)
          Map<String, dynamic>.from(r['payload'] as Map),
      ];
    } catch (_) {
      return const []; // table missing / offline -> built-in fallback
    }
  }
}

final questionsRepositoryProvider =
    Provider<QuestionsRepository>((ref) => QuestionsRepository(ref.watch(supabaseProvider)));
