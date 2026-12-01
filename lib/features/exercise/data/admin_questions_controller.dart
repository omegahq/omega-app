import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/data/profile_controller.dart';
import '../data/questions_repository.dart';
import '../domain/reasoning_question.dart';

/// All reasoning-logic rows (active and inactive) for the admin editor.
/// Read-only for non-admins; writes are rejected by RLS anyway.
final adminQuestionsProvider =
    FutureProvider<List<ReasoningQuestion>>((ref) async {
  final repo = ref.read(questionsRepositoryProvider);
  final rows = await repo.listAll(kind: 'reasoning-logic');
  return [for (final r in rows) ReasoningQuestion.fromRow(r)];
});

final adminQuestionActionsProvider =
    Provider<AdminQuestionActions>((ref) => AdminQuestionActions(ref));

class AdminQuestionActions {
  AdminQuestionActions(this._ref);
  final Ref _ref;

  QuestionsRepository get _repo => _ref.read(questionsRepositoryProvider);

  Future<void> save(ReasoningQuestion q) async {
    if (q.id == null) {
      await _repo.insert(kind: q.kind, payload: q.toPayload(), active: q.active);
    } else {
      await _repo.updateRow(q.id!,
          payload: q.toPayload(), active: q.active);
    }
    _ref.invalidate(adminQuestionsProvider);
  }

  Future<void> toggleActive(ReasoningQuestion q) async {
    await _repo.updateRow(q.id!, active: !q.active);
    _ref.invalidate(adminQuestionsProvider);
  }

  Future<void> delete(ReasoningQuestion q) async {
    await _repo.deleteRow(q.id!);
    _ref.invalidate(adminQuestionsProvider);
  }
}

/// Cached admin flag for the settings entry (state, not a live read).
final isAdminProvider = Provider<bool>(
    (ref) => ref.watch(profileProvider.select((p) => p.isAdmin)));
