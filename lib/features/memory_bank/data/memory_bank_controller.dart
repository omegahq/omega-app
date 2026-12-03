import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../profile/data/profile_controller.dart';
import '../domain/memory_bank.dart';
import 'memory_repository.dart';
import '../../demo/data/demo_mode.dart';
import '../../demo/domain/demo_memories.dart';

final memoryBankStoreProvider =
    Provider<MemoryBankStore>((ref) => MemoryBankStore(ref.watch(dataPrefsProvider)));

/// Items for the current subject: remote memory_items when Supabase is
/// configured, else the on-device store. Remote wins (cross-device); any
/// remote failure falls back to local.
final memoryItemsProvider = FutureProvider<List<MemoryItem>>((ref) async {
  // Demo mode: the prototype's static memories, never the user's own bank.
  if (ref.watch(demoModeActiveProvider)) return demoMemories;
  final personId = ref.watch(profileProvider).currentPerson?.id;
  final repo = ref.read(memoryRepositoryProvider);
  try {
    final rows = await repo.list(personId: personId);
    if (rows.isNotEmpty) return [for (final r in rows) MemoryItem.fromJson(r)];
  } catch (_) {}
  return [
    for (final r in ref.read(memoryBankStoreProvider).load(personId: personId))
      MemoryItem.fromJson(r, local: true),
  ];
});

/// Mutations. Writes remote when possible and mirrors into the local store
/// so the bank survives offline; always invalidates [memoryItemsProvider].
final memoryBankActionsProvider = Provider<MemoryBankActions>(
    (ref) => MemoryBankActions(ref));

class MemoryBankActions {
  MemoryBankActions(this._ref);
  final Ref _ref;

  Future<MemoryItem> add({
    required String category,
    required String title,
    String? relationship,
    String? itemDate,
    String? description,
    File? photo,
  }) async {
    if (_ref.read(demoModeActiveProvider)) {
      // Demo mode writes nothing: the item is returned but not stored.
      return MemoryItem(
          id: 'demo-new',
          category: category,
          title: title,
          relationship: relationship,
          itemDate: itemDate,
          description: description,
          local: true);
    }
    final personId = _ref.read(profileProvider).currentPerson?.id;
    final repo = _ref.read(memoryRepositoryProvider);
    final id = const Uuid().v4();
    var local = true;
    String? photoPath = photo?.path;
    try {
      await repo.add(
        id: id,
        category: category,
        title: title,
        description: description,
        relationship: relationship,
        itemDate: itemDate,
        personId: personId,
        photo: photo,
      );
      if (repo.isConfigured) local = false;
    } catch (_) {}
    final item = MemoryItem(
      id: id,
      category: category,
      title: title,
      personId: personId,
      relationship: relationship,
      itemDate: itemDate,
      description: description,
      photoPath: photoPath,
      local: local,
    );
    if (local) {
      await _ref.read(memoryBankStoreProvider).saveItem(item.toLocalJson());
    }
    _ref.invalidate(memoryItemsProvider);
    return item;
  }

  Future<void> remove(MemoryItem item) async {
    if (_ref.read(demoModeActiveProvider)) return;
    if (item.local) {
      await _ref.read(memoryBankStoreProvider).remove(item.id);
    } else {
      try {
        await _ref
            .read(memoryRepositoryProvider)
            .remove(item.id, photoPath: item.photoPath);
      } catch (_) {}
    }
    _ref.invalidate(memoryItemsProvider);
  }
}

/// Signed URL for a remote item photo (private bucket, 1h expiry). Local
/// items render from their file path instead and never call this.
final memoryPhotoUrlProvider =
    FutureProvider.family<String?, String>((ref, path) async {
  try {
    return await ref.read(memoryRepositoryProvider).signedPhotoUrl(path);
  } catch (_) {
    return null;
  }
});
