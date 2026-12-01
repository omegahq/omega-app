import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../exercise/data/exercise_sessions_repository.dart';
import '../../exercise/domain/exercise_models.dart';
import '../../profile/data/profile_controller.dart';
import '../domain/progress_data.dart';

/// Sessions for the current subject: remote exercise_sessions when Supabase
/// is configured, else the local omega_session_log. Remote wins because it
/// covers other devices; on failure the local log is used.
final progressSessionsProvider =
    FutureProvider<List<SessionRow>>((ref) async {
  final personId = ref.watch(profileProvider).currentPerson?.id;
  final remote = ref.read(exerciseSessionsRepositoryProvider);
  try {
    final rows = await remote.listSessions(personId: personId);
    if (rows.isNotEmpty) {
      return [for (final r in rows) SessionRow.fromJson(r)];
    }
  } catch (_) {}
  return [
    for (final r
        in ref.read(exerciseHistoryStoreProvider).sessionLog(personId: personId))
      SessionRow.fromJson(r),
  ];
});
