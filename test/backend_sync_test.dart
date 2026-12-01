import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/exercise/data/exercise_sessions_repository.dart';
import 'package:omega_app/features/exercise/data/questions_repository.dart';
import 'package:omega_app/features/schedule/data/schedule_repository.dart';

/// The new backend repositories take a nullable SupabaseClient; without one
/// (app running offline / unconfigured) every method must no-op instead of
/// throwing.
void main() {
  test('ExerciseSessionsRepository no-ops without a client', () async {
    final repo = ExerciseSessionsRepository(null);
    expect(repo.configured, isFalse);
    await repo.saveSession(skill: 'memory', score: 30, accuracy: 75);
    expect(await repo.latestAccuracies(), isEmpty);
  });

  test('ScheduleRepository no-ops without a client', () async {
    final repo = ScheduleRepository(null);
    await repo.save(days: const ['sun'], plan: const []);
    expect(await repo.load(), isNull);
  });

  test('QuestionsRepository returns empty without a client', () async {
    final repo = QuestionsRepository(null);
    expect(await repo.active('reasoning-logic'), isEmpty);
  });
}
