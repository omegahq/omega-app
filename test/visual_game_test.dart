import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/exercise/presentation/games/visual_game.dart';

void main() {
  test('every round has four different pictures and exactly one match', () {
    final rng = Random(7);
    for (var i = 0; i < 2000; i++) {
      final r = buildVisualRound(rng);
      final looks = r.options.map((o) => o.look).toList();
      expect(looks.toSet().length, 4, reason: looks.join(' | '));
      expect(looks.where((l) => l == r.target.look).length, 1);
      expect(r.options[r.correctIdx].look, r.target.look);
    }
  });
}
