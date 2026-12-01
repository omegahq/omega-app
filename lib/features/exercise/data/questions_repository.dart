import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dart:typed_data';

import '../../../core/config/env.dart';
import '../../../core/network/supabase_client.dart';
import '../domain/bank_question.dart';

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
      ].where(bankPayloadServable).toList();
    } catch (_) {
      return const []; // table missing / offline -> built-in fallback
    }
  }
}

/// Admin CRUD over the whole bank, including inactive rows. RLS already
/// restricts writes to admins; the UI hides this behind ProfileState.isAdmin.
extension QuestionsAdmin on QuestionsRepository {
  Future<List<Map<String, dynamic>>> listAll({String? kind}) async {
    final c = _client;
    if (c == null) return const [];
    var q = c.from('questions').select('id, kind, payload, active, created_at');
    if (kind != null) q = q.eq('kind', kind);
    return List<Map<String, dynamic>>.from(await q.order('created_at'));
  }

  Future<void> insert({
    required String kind,
    required Map<String, dynamic> payload,
    bool active = true,
  }) async {
    final c = _client;
    if (c == null) return;
    await c.from('questions').insert(
        {'kind': kind, 'payload': payload, 'active': active});
  }

  Future<void> updateRow(String id,
      {Map<String, dynamic>? payload, bool? active}) async {
    final c = _client;
    if (c == null) return;
    await c.from('questions').update({
      if (payload != null) 'payload': payload,
      if (active != null) 'active': active,
    }).eq('id', id);
  }

  /// Public URL of an object in the question-images bucket, or null in local
  /// mode. Pure string work, no request is made.
  String? imageUrl(String path) {
    final c = _client;
    if (c == null || path.isEmpty) return null;
    return c.storage.from(Env.questionImageBucket).getPublicUrl(path);
  }

  /// Uploads (or replaces) an image under [name] and returns the object name.
  /// Admin only: the bucket policies reject everyone else. Throws on failure.
  Future<String?> uploadImage(String name, Uint8List bytes) async {
    final c = _client;
    if (c == null) return null;
    await c.storage.from(Env.questionImageBucket).uploadBinary(
          name,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            cacheControl: '86400',
            contentType: switch (name.split('.').last) {
              'png' => 'image/png',
              'webp' => 'image/webp',
              _ => 'image/jpeg',
            },
          ),
        );
    return name;
  }

  Future<void> deleteRow(String id) async {
    final c = _client;
    if (c == null) return;
    await c.from('questions').delete().eq('id', id);
  }
}

final questionsRepositoryProvider =
    Provider<QuestionsRepository>((ref) => QuestionsRepository(ref.watch(supabaseProvider)));
