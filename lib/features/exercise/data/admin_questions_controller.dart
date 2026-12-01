import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/data/profile_controller.dart';
import '../data/questions_repository.dart';
import '../domain/bank_question.dart';

/// Kind filter for the admin editor; null shows every kind.
class AdminKindFilter extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? kind) => state = kind;
}

final adminKindFilterProvider =
    NotifierProvider<AdminKindFilter, String?>(AdminKindFilter.new);

/// When on, the editor lists only rows still waiting for their picture.
class AdminNeedsImageFilter extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle() => state = !state;
}

final adminNeedsImageFilterProvider =
    NotifierProvider<AdminNeedsImageFilter, bool>(AdminNeedsImageFilter.new);

/// Bank rows (active and inactive) for the admin editor, optionally one kind.
/// Read-only for non-admins; writes are rejected by RLS anyway.
final adminQuestionsProvider =
    FutureProvider<List<BankQuestion>>((ref) async {
  final repo = ref.read(questionsRepositoryProvider);
  final kind = ref.watch(adminKindFilterProvider);
  final rows = await repo.listAll(kind: kind);
  return [for (final r in rows) BankQuestion.fromRow(r)];
});

final adminQuestionActionsProvider =
    Provider<AdminQuestionActions>((ref) => AdminQuestionActions(ref));

class AdminQuestionActions {
  AdminQuestionActions(this._ref);
  final Ref _ref;

  QuestionsRepository get _repo => _ref.read(questionsRepositoryProvider);

  Future<void> save(BankQuestion q) async {
    if (q.id == null) {
      await _repo.insert(kind: q.kind, payload: q.toPayload(), active: q.active);
    } else {
      await _repo.updateRow(q.id!,
          payload: q.toPayload(), active: q.active);
    }
    _ref.invalidate(adminQuestionsProvider);
  }

  Future<void> toggleActive(BankQuestion q) async {
    await _repo.updateRow(q.id!, active: !q.active);
    _ref.invalidate(adminQuestionsProvider);
  }

  Future<void> delete(BankQuestion q) async {
    await _repo.deleteRow(q.id!);
    _ref.invalidate(adminQuestionsProvider);
  }
}

/// Cached admin flag for the settings entry (state, not a live read).
final isAdminProvider = Provider<bool>(
    (ref) => ref.watch(profileProvider.select((p) => p.isAdmin)));
