import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/exercise/domain/exercise_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WorkoutQueueStore', () {
    test('builds a fresh top-3 queue from the plan and persists it', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = WorkoutQueueStore(prefs);
      final q = store.getQueue(const [
        (key: 'attention', rank: 2, minutes: 10),
        (key: 'memory', rank: 1, minutes: 10),
        (key: 'problem', rank: 3, minutes: 8),
        (key: 'visual', rank: 4, minutes: 8),
      ]);
      expect(q.map((e) => e.key), ['memory', 'attention', 'problem']);
      expect(q.every((e) => !e.done), isTrue);
      // Same day -> persisted queue returned unchanged.
      final again = store.getQueue(const []);
      expect(again.map((e) => e.key), ['memory', 'attention', 'problem']);
    });

    test('rebuilds when the stored queue is from another day', () async {
      SharedPreferences.setMockInitialValues({
        'omega_workout_date': '2000-01-01',
        'omega_workout_queue':
            '[{"key":"visual","minutes":8,"rank":1,"done":true}]',
      });
      final prefs = await SharedPreferences.getInstance();
      final store = WorkoutQueueStore(prefs);
      final q = store.getQueue(const []);
      // Default plan.
      expect(q.map((e) => e.key), ['memory', 'attention', 'problem']);
    });
  });

  group('ExerciseHistoryStore', () {
    test('lastSessionScore ignores today and reads the last prior day',
        () async {
      SharedPreferences.setMockInitialValues({
        // Last non-today entry wins, like the prototype's getLastSessionScore.
        'omega_history_memory':
            '[{"date":"2999-01-01","rounds":[{"success":true}]},'
                '{"date":"2026-11-30","rounds":[{"success":true},{"success":false}]}]',
      });
      final prefs = await SharedPreferences.getInstance();
      final store = ExerciseHistoryStore(prefs);
      expect(store.lastSessionScore('memory'), 50);
      expect(store.lastSessionScore('attention'), isNull);
    });

    test('saveExerciseResult keeps accuracy and score', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = ExerciseHistoryStore(prefs);
      store.saveExerciseResult('memory', 75, 40);
      expect(store.skillAccuracy('memory'), 75);
      expect(prefs.getString('omega_last_exercise_result'), contains('40'));
    });
  });
}
