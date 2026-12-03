import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/features/voice_agent/domain/session_games.dart';

void main() {
  test('every game type builds for every persona and level, many seeds', () {
    for (final persona in Persona.values) {
      for (var level = 1; level <= 5; level++) {
        for (var seed = 0; seed < 40; seed++) {
          final e = GameEngine(Random(seed));
          for (final t in categoryGames[persona]!.values.expand((x) => x)) {
            final g = e.make(persona, level, force: t);
            final tag = '$persona $t L$level seed$seed';
            expect(g.type, t, reason: tag);
            expect(g.question, isNotEmpty, reason: tag);
            expect(g.answerText, isNotEmpty, reason: tag);
            if (t == GameType.match) {
              expect(g.cards.length.isEven, isTrue, reason: tag);
              for (final c in g.cards.toSet()) {
                expect(g.cards.where((x) => x == c).length, 2, reason: tag);
              }
            } else if (t == GameType.order) {
              expect(g.sequence.length, g.options.length, reason: tag);
              expect({...g.sequence}.length, g.sequence.length, reason: tag);
              expect(g.options.map((o) => o.value).toSet(),
                  g.sequence.toSet(), reason: tag);
            } else {
              final hits =
                  g.options.where((o) => o.value == g.answer).length;
              expect(hits, 1, reason: '$tag has $hits right options');
              expect(g.options.length, greaterThanOrEqualTo(2), reason: tag);
              // options are unique, so there is exactly one tap that is right
              if (t != GameType.odd) {
                expect(g.options.map((o) => o.value).toSet().length,
                    g.options.length,
                    reason: tag);
              }
            }
          }
        }
      }
    }
  });

  test('numeric answers are never negative and are among the options', () {
    final e = GameEngine(Random(7));
    for (var i = 0; i < 300; i++) {
      for (final t in [GameType.math, GameType.missing, GameType.count]) {
        final g = e.make(Persona.adult, 1 + i % 5, force: t);
        expect(g.answer as int, greaterThanOrEqualTo(0));
        expect(g.options.any((o) => o.value == g.answer), isTrue);
      }
    }
  });

  test('a forced type is honoured, otherwise it never repeats back to back',
      () {
    final e = GameEngine(Random(1));
    expect(e.make(Persona.kid, 1, force: GameType.color).type, GameType.color);
    // kids have no trivia: a forced type the persona lacks falls back to random
    expect(e.make(Persona.kid, 1, force: GameType.trivia).type,
        isNot(GameType.trivia));
    var last = e.make(Persona.adult, 1).type;
    for (var i = 0; i < 200; i++) {
      final t = e.make(Persona.adult, 1).type;
      expect(t, isNot(last));
      last = t;
    }
  });

  test('vanish drops exactly one of the shown items', () {
    final e = GameEngine(Random(3));
    for (var i = 0; i < 50; i++) {
      final g = e.make(Persona.adult, 2, force: GameType.vanish);
      final before = g.preview!.split(' ');
      final after = g.after!.split(' ');
      expect(before.length - after.length, 1);
      final gone = before.where((x) => !after.contains(x)).single;
      expect(g.answer, gone);
      expect(g.hold, greaterThan(1000));
    }
  });

  test('stars and levels: wrong never lowers, adults start at level 3', () {
    final p = GameProgress();
    expect(p.record(false, false, Persona.kid), isFalse);
    expect((p.stars, p.points, p.games, p.correct), (0, 2, 1, 0));
    expect(p.record(true, true, Persona.kid), isFalse); // 17 points, level 1
    expect(p.level, 1);
    for (var i = 0; i < 3; i++) {
      p.record(true, true, Persona.kid);
    }
    expect(p.points, 62);
    expect(p.level, 2); // 1 + 62 ~/ 60
    final a = GameProgress();
    expect(a.record(true, true, Persona.adult), isTrue); // level 1 -> 3
    expect(a.level, 3);
    for (var i = 0; i < 40; i++) {
      a.record(true, true, Persona.adult);
    }
    expect(a.level, 5); // capped
    final stars = a.stars;
    a.record(false, false, Persona.adult);
    expect(a.stars, stars);
    expect(a.level, 5);
  });

  test('categories cover every game of a persona exactly once', () {
    for (final p in Persona.values) {
      final all = categoryGames[p]!.values.expand((x) => x).toList();
      expect(all.toSet().length, all.length);
      for (final t in all) {
        expect(categoryOf(p, t).id, isNotEmpty);
        expect(gameInfo[t], isNotNull);
      }
    }
    expect(categoryGames[Persona.adult]!.values.expand((x) => x).length, 10);
    expect(categoryGames[Persona.kid]!.values.expand((x) => x).length, 10);
  });
}
