import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/env.dart';
import '../../../core/network/supabase_client.dart';

/// Memory bank data access. Replaces `POST /api/memories` (multer upload) and
/// `GET /api/memories`: photos go to the `memory-photos` Storage bucket under
/// `<owner uid>/memories/<id>.jpg`, metadata to the `memory_items` table.
///
/// No UI uses this yet (personal-memory-bank.html is not ported).
class MemoryRepository {
  MemoryRepository(this._client);
  final SupabaseClient? _client;

  Future<List<Map<String, dynamic>>> list({String? personId}) async {
    final c = _client;
    if (c == null) return const [];
    var q = c.from('memory_items').select();
    q = personId == null ? q.isFilter('person_id', null) : q.eq('person_id', personId);
    return List<Map<String, dynamic>>.from(await q.order('created_at'));
  }

  Future<void> add({
    required String category, // person | place | event
    required String title,
    String? description,
    String? personId,
    File? photo,
  }) async {
    final c = _client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) return;
    final id = const Uuid().v4();
    String? path;
    if (photo != null) {
      path = '$uid/memories/$id.jpg';
      await c.storage.from(Env.memoryBucket).upload(path, photo);
    }
    await c.from('memory_items').insert({
      'id': id,
      'owner_id': uid,
      'person_id': personId,
      'category': category,
      'title': title,
      'description': description,
      'photo_path': path,
    });
  }

  /// Short-lived URL for a private photo.
  Future<String?> signedPhotoUrl(String path) async {
    final c = _client;
    if (c == null) return null;
    return c.storage.from(Env.memoryBucket).createSignedUrl(path, 3600);
  }
}

final memoryRepositoryProvider =
    Provider<MemoryRepository>((ref) => MemoryRepository(ref.watch(supabaseProvider)));
