import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/env.dart';
import '../../demo/data/demo_mode.dart';

/// Memory bank data access. Replaces `POST /api/memories` (multer upload) and
/// `GET /api/memories`: photos go to the `memory-photos` Storage bucket under
/// `<owner uid>/memories/<id>.jpg`, metadata to the `memory_items` table.
///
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

  bool get isConfigured => _client != null;

  Future<void> add({
    String? id,
    required String category, // person | place | event | thing | date
    required String title,
    String? description,
    String? relationship,
    String? itemDate, // ISO yyyy-mm-dd
    String? personId,
    Uint8List? photo,
  }) async {
    final c = _client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) return;
    final itemId = id ?? const Uuid().v4();
    String? path;
    if (photo != null) {
      path = '$uid/memories/$itemId.jpg';
      await c.storage.from(Env.memoryBucket).uploadBinary(path, photo);
    }
    await c.from('memory_items').insert({
      'id': itemId,
      'owner_id': uid,
      'person_id': personId,
      'category': category,
      'title': title,
      'description': description,
      'relationship': relationship,
      'item_date': itemDate,
      'photo_path': path,
    });
  }

  Future<void> update({
    required String id,
    String? title,
    String? description,
  }) async {
    final c = _client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) return;
    await c.from('memory_items').update({
      if (title != null) 'title': title,
      if (description != null) 'description': description,
    }).eq('id', id).eq('owner_id', uid);
  }

  Future<void> remove(String id, {String? photoPath}) async {
    final c = _client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) return;
    await c.from('memory_items').delete().eq('id', id).eq('owner_id', uid);
    if (photoPath != null) {
      await c.storage.from(Env.memoryBucket).remove([photoPath]);
    }
  }

  /// Short-lived URL for a private photo.
  Future<String?> signedPhotoUrl(String path) async {
    final c = _client;
    if (c == null) return null;
    return c.storage.from(Env.memoryBucket).createSignedUrl(path, 3600);
  }
}

final memoryRepositoryProvider =
    Provider<MemoryRepository>((ref) => MemoryRepository(ref.watch(dataClientProvider)));
