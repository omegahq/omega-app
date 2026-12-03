import 'dart:math';

import 'game_data.dart';

/// Engine for the mini games inside the companion call, ported from
/// personal-memory-play.html (`makeGame`, `K`, `CATS`, `GAMES`, `CAT_GAMES`).
/// Pure Dart: no widgets, no clock, the random source is injected so the
/// output is testable.

enum GameType {
  vanish,
  match,
  animal,
  odd,
  color,
  count,
  pattern,
  order,
  math,
  missing,
  wordodd,
  trivia,
}

enum Persona { adult, kid }

class GameCategory {
  const GameCategory(this.id, this.icon, this.color, this.en, this.ar);
  final String id, icon, en, ar;

  /// 0xAARRGGBB, the category tint (`--gc` in the prototype).
  final int color;
}

const gameCategories = <GameCategory>[
  GameCategory('memory', '🧠', 0xFF8B5CF6, 'Memory', 'الذاكرة'),
  GameCategory('attention', '👀', 0xFFF59E0B, 'Attention', 'الانتباه'),
  GameCategory('problem', '🧩', 0xFF10B981, 'Problem Solving', 'حل المشكلات'),
  GameCategory('numbers', '🔢', 0xFF3B82F6, 'Numbers', 'الحساب'),
];

class GameInfo {
  const GameInfo(this.icon, this.en, this.ar);
  final String icon, en, ar;
}

const gameInfo = <GameType, GameInfo>{
  GameType.vanish: GameInfo('🫥', 'What vanished?', 'إيه اللي اختفى؟'),
  GameType.match: GameInfo('🃏', 'Match pairs', 'كروت متشابهة'),
  GameType.animal: GameInfo('🐶', 'Find the animal', 'فين الحيوان؟'),
  GameType.odd: GameInfo('🔎', 'Odd one out', 'الشكل المختلف'),
  GameType.color: GameInfo('🎨', 'Find the color', 'دوّر على اللون'),
  GameType.count: GameInfo('🧮', 'Count them', 'عدّ الحاجات'),
  GameType.pattern: GameInfo('🔁', 'Complete pattern', 'كمّل النمط'),
  GameType.order: GameInfo('📶', 'Put in order', 'رتّب الأرقام'),
  GameType.math: GameInfo('➕', 'Quick math', 'حساب سريع'),
  GameType.missing: GameInfo('❓', 'Missing number', 'الرقم الناقص'),
  GameType.wordodd: GameInfo('🔤', 'Odd word', 'الكلمة الغريبة'),
  GameType.trivia: GameInfo('🎓', 'Trivia', 'ثقافة عامة'),
};

/// Which games each persona gets inside each category.
const categoryGames = <Persona, Map<String, List<GameType>>>{
  Persona.adult: {
    'memory': [GameType.vanish, GameType.match],
    'attention': [GameType.odd, GameType.count],
    'problem': [GameType.pattern, GameType.wordodd, GameType.trivia],
    'numbers': [GameType.math, GameType.missing, GameType.order],
  },
  Persona.kid: {
    'memory': [GameType.vanish, GameType.match],
    'attention': [GameType.animal, GameType.odd, GameType.color],
    'problem': [GameType.pattern, GameType.order],
    'numbers': [GameType.count, GameType.math, GameType.missing],
  },
};

GameCategory categoryOf(Persona p, GameType t) => gameCategories.firstWhere(
    (c) => categoryGames[p]![c.id]!.contains(t),
    orElse: () => gameCategories.first);

class GameOption {
  const GameOption(this.text, this.value);

  /// What the button shows.
  final String text;

  /// What identifies it: compared with [Game.answer].
  final Object value;
}

class Game {
  Game(this.type);
  GameType type;

  /// The prompt shown on the card.
  String question = '';

  /// A second prompt shown once the items vanish (vanish only).
  String? question2;

  /// The line shown above the options (a sequence, emoji to count, ...).
  String show = '';

  /// Vanish: the items first shown, then the same items minus one.
  String? preview, after;

  /// How long the preview stays up, in milliseconds (vanish).
  int hold = 0;

  List<GameOption> options = const [];

  /// The value of the right option. Null for match and order.
  Object? answer;

  /// The right answer as text, for the secret note to the companion.
  String answerText = '';

  /// Match: the shuffled cards, each emoji twice.
  List<String> cards = const [];

  /// Order: the values in the order they must be tapped.
  List<int> sequence = const [];

  /// Many small options (odd one out for adults).
  bool small = false;

  /// Word-style options use wider buttons.
  bool get wide => type == GameType.wordodd || type == GameType.trivia;
}

/// Stars, level and counters (`K` in the prototype).
class GameProgress {
  int games = 0, correct = 0, stars = 0, points = 0, level = 1;

  /// Records a finished game. A wrong answer never lowers stars or level.
  /// Returns true when the level went up.
  bool record(bool ok, bool first, Persona persona) {
    games++;
    if (!ok) {
      points += 2;
      return false;
    }
    correct++;
    stars++;
    points += first ? 15 : 10;
    final lv = min(5, (persona == Persona.adult ? 3 : 1) + points ~/ 60);
    final up = lv > level;
    level = lv;
    return up;
  }
}

class GameEngine {
  GameEngine([Random? random]) : _r = random ?? Random();
  final Random _r;
  GameType? _last;

  int _rnd(int n) => _r.nextInt(n);

  List<T> _shuffle<T>(Iterable<T> a) {
    final l = [...a];
    for (var i = l.length - 1; i > 0; i--) {
      final j = _rnd(i + 1);
      final t = l[i];
      l[i] = l[j];
      l[j] = t;
    }
    return l;
  }

  List<T> _pick<T>(Iterable<T> a, int n) => _shuffle(a).take(n).toList();

  int _nOpts(int level) => min(5, 3 + (level - 1) ~/ 2);

  List<GameOption> _numOpts(int ans, bool wide, int level) {
    final s = <int>{ans};
    for (final d in wide
        ? const [1, -1, 2, -2, 5, -5, 10, -10, 20, -20]
        : const [1, -1, 2, -2, 3, -3]) {
      if (ans + d >= 0) s.add(ans + d);
    }
    final rest = _shuffle(s.where((x) => x != ans))
        .take((wide ? 5 : _nOpts(level)) - 1);
    return [
      for (final v in _shuffle([ans, ...rest])) GameOption('$v', v),
    ];
  }

  List<GameOption> _textOpts(Iterable<String> a) =>
      [for (final x in a) GameOption(x, x)];

  /// Builds one game. [force] picks the type when the persona has it,
  /// otherwise a random one that differs from the last (when possible).
  Game make(Persona persona, int level, {GameType? force}) {
    final adult = persona == Persona.adult;
    final n = _nOpts(level);
    final types = categoryGames[persona]!.values.expand((x) => x).toList();
    var t = (force != null && types.contains(force)) ? force : null;
    if (t == null) {
      do {
        t = types[_rnd(types.length)];
      } while (t == _last && types.length > 1);
    }
    _last = t;
    final g = Game(t);
    final animals = gameAnimals.map((x) => x.$1).toList();

    switch (t) {
      case GameType.animal:
        final o = _pick(gameAnimals, n);
        g
          ..question = 'فين ${o[0].$2}؟ 🔎'
          ..options = [
            for (final x in _shuffle(o)) GameOption(x.$1, x.$1),
          ]
          ..answer = o[0].$1
          ..answerText = o[0].$2;
      case GameType.odd:
        late String a, b;
        late int size;
        if (adult) {
          final s = gameSimilar[_rnd(gameSimilar.length)];
          final p = _shuffle([s.$1, s.$2]);
          a = p[0];
          b = p[1];
          size = min(20, 10 + 2 * level);
          g.small = true;
        } else {
          final p = _pick([...gameFruits, ...animals], 2);
          a = p[0];
          b = p[1];
          size = min(9, 4 + level);
        }
        final idx = _rnd(size);
        g
          ..question = 'اكتشف الشكل المختلف 👀'
          ..options = [
            for (var i = 0; i < size; i++) GameOption(i == idx ? b : a, i),
          ]
          ..answer = idx
          ..answerText = b;
      case GameType.count:
        final e = _pick(['⭐', '🍎', '🎈', '🐟'], 1)[0];
        if (adult) {
          final c = 6 + _rnd(min(6, 2 + level));
          final d = _pick(['🌸', '🍋', '🔔', '🧩', '🚗'], 1)[0];
          final nd = 8 + _rnd(7);
          g
            ..question = 'كام $e بس هنا؟ (من غير الباقي)'
            ..show = _shuffle([
              for (var i = 0; i < c; i++) e,
              for (var i = 0; i < nd; i++) d,
            ]).join(' ')
            ..options = _numOpts(c, true, level)
            ..answer = c
            ..answerText = '$c';
        } else {
          final c = 2 + _rnd(min(5, 1 + level));
          g
            ..question = 'كام $e هنا؟'
            ..show = e * c
            ..options = _numOpts(c, false, level)
            ..answer = c
            ..answerText = '$c';
        }
      case GameType.vanish:
        final pool = adult ? gameObjects : animals;
        final cnt = adult ? min(9, 6 + level) : min(5, 2 + level);
        final items = _pick(pool, cnt);
        final miss = items[_rnd(cnt)];
        g
          ..question = 'افتكر الحاجات دي… 🧠'
          ..preview = items.join(' ')
          ..after = items.where((x) => x != miss).join(' ')
          ..question2 = 'إيه اللي اختفى؟ 🫥'
          ..options = _textOpts(_shuffle([
            miss,
            ..._pick(pool.where((x) => !items.contains(x)), adult ? 3 : 2),
          ]))
          ..answer = miss
          ..answerText = miss
          ..hold = adult ? cnt * 800 + 1200 : cnt * 1200 + 1500;
      case GameType.color:
        final tg = gameColors[_rnd(gameColors.length)];
        final o = _shuffle([
          tg,
          ..._pick(gameColors.where((x) => x != tg), n - 1),
        ]);
        g
          ..question = 'دوس على اللون ${tg.$2} 🎨'
          ..options = [for (final x in o) GameOption(x.$1, x.$1)]
          ..answer = tg.$1
          ..answerText = tg.$2;
      case GameType.pattern:
        final cs = _pick(['🔴', '🔵', '🟡', '🟢', '🟣', '🟠'], 4);
        final (a, b, c, d) = (cs[0], cs[1], cs[2], cs[3]);
        late List<String> opts;
        late String ans;
        if (adult) {
          if (level < 2) {
            g.show = [a, a, b, c, a, a, b, '❓'].join(' ');
            ans = c;
          } else if (level < 4) {
            g.show = [a, b, b, c, c, c, a, b, b, '❓'].join(' ');
            ans = c;
          } else {
            g.show = [a, b, c, c, b, a, a, b, c, c, b, '❓'].join(' ');
            ans = a;
          }
          opts = _shuffle([a, b, c, d]);
        } else if (level < 3) {
          g.show = [a, b, a, b, a, '❓'].join(' ');
          opts = _shuffle([a, b, d]);
          ans = b;
        } else {
          g.show = [a, b, c, a, b, '❓'].join(' ');
          opts = _shuffle([a, b, c, d]);
          ans = c;
        }
        g
          ..options = _textOpts(opts)
          ..question = 'كمّل النمط 🔁'
          ..answer = ans
          ..answerText = ans;
      case GameType.missing:
        late List<int> arr;
        late int h;
        if (adult) {
          final ty = _rnd(level > 1 ? 5 : 3);
          if (ty == 0) {
            final st = 5 + _rnd(50);
            final step = const [3, 4, 6, 7, 8, 9, 12][_rnd(7)];
            arr = [for (var i = 0; i < 6; i++) st + i * step];
          } else if (ty == 1) {
            final st = 1 + _rnd(4), r = 2 + _rnd(2);
            arr = [for (var i = 0; i < 5; i++) st * pow(r, i).toInt()];
          } else if (ty == 2) {
            final k = 2 + _rnd(6);
            arr = [for (var i = 0; i < 5; i++) (k + i) * (k + i)];
          } else if (ty == 3) {
            arr = [1 + _rnd(5), 1 + _rnd(5)];
            for (var i = 2; i < 6; i++) {
              arr.add(arr[i - 1] + arr[i - 2]);
            }
          } else {
            final st = 1 + _rnd(10);
            arr = [st];
            for (var i = 1; i < 6; i++) {
              arr.add(arr[i - 1] + 1 + i * 2);
            }
          }
          h = 2 + _rnd(arr.length - 3);
        } else {
          final st = 1 + _rnd(5), step = level > 2 ? 2 : 1;
          arr = [for (var i = 0; i < 5; i++) st + i * step];
          h = 1 + _rnd(3);
        }
        g
          ..question = 'إيه الرقم الناقص؟ 🔢'
          ..show = [
            for (var i = 0; i < arr.length; i++) i == h ? '❓' : '${arr[i]}',
          ].join('  ')
          ..options = _numOpts(arr[h], adult, level)
          ..answer = arr[h]
          ..answerText = '${arr[h]}';
      case GameType.math:
        late int r;
        late String txt;
        if (adult) {
          final op = _rnd(level > 2 ? 7 : 6);
          switch (op) {
            case 0:
              final a = 25 + _rnd(70), b = 18 + _rnd(60);
              r = a + b;
              txt = '$a + $b';
            case 1:
              final a = 80 + _rnd(120), b = 17 + _rnd(60);
              r = a - b;
              txt = '$a − $b';
            case 2:
              final a = 6 + _rnd(9), b = 6 + _rnd(9);
              r = a * b;
              txt = '$a × $b';
            case 3:
              final a = 6 + _rnd(7), b = 6 + _rnd(7), c = 11 + _rnd(40);
              r = a * b + c;
              txt = '$a × $b + $c';
            case 4:
              final a = 3 + _rnd(13), b = 3 + _rnd(13), c = 3 + _rnd(7);
              r = (a + b) * c;
              txt = '($a + $b) × $c';
            case 5:
              final b = 3 + _rnd(9);
              r = 6 + _rnd(15);
              txt = '${b * r} ÷ $b';
            default:
              final p = const [10, 20, 25, 50][_rnd(4)];
              final base = 20 * (2 + _rnd(15));
              r = base * p ~/ 100;
              txt = '$p% من $base';
          }
        } else {
          final a = 1 + _rnd(3 + level), b = 1 + _rnd(3 + level);
          r = a + b;
          txt = '$a + $b';
        }
        g
          ..question = '$txt = ❓'
          ..options = _numOpts(r, adult, level)
          ..answer = r
          ..answerText = '$r';
      case GameType.match:
        final pairs = adult ? min(8, 5 + level) : min(4, 2 + (level / 2).ceil());
        final e = _pick(
            adult ? [...gameObjects, ...gameFruits] : [...animals, ...gameFruits],
            pairs);
        g
          ..question = 'لاقي الكروت المتشابهة 🃏'
          ..cards = _shuffle([...e, ...e])
          ..answerText = 'الكروت المتشابهة';
      case GameType.wordodd:
        late List<String> main;
        late String intruder;
        if (level >= 2 && _rnd(2) == 0) {
          final h = gameHardWordSets[_rnd(gameHardWordSets.length)];
          main = _pick(h.$1, 4);
          intruder = h.$2[_rnd(h.$2.length)];
        } else {
          final sets = _pick(gameWordSets, 2);
          main = _pick(sets[0], 4);
          intruder = sets[1][_rnd(sets[1].length)];
        }
        g
          ..question = 'أي كلمة مش من نفس المجموعة؟ 🧩'
          ..options = _textOpts(_shuffle([...main, intruder]))
          ..answer = intruder
          ..answerText = intruder;
      case GameType.trivia:
        final q = gameTrivia[_rnd(gameTrivia.length)];
        g
          ..question = q.$1
          ..options = _textOpts(_shuffle([q.$2, ...q.$3]))
          ..answer = q.$2
          ..answerText = q.$2;
      case GameType.order:
        final int c = adult ? 5 + min<int>(3, level - 1) : 3 + min<int>(2, level - 1);
        final vals = adult
            ? _pick([for (var i = 0; i < 190; i++) i + 10], c)
            : [for (var i = 0; i < c; i++) i + 1];
        final desc = adult && _rnd(2) == 1;
        g
          ..sequence = ([...vals]..sort((x, y) => desc ? y - x : x - y))
          ..question = desc
              ? 'دوس على الأرقام من الأكبر للأصغر 👆'
              : 'دوس على الأرقام من الأصغر للأكبر 👆'
          ..options = [
            for (final v in _shuffle(vals)) GameOption('$v', v),
          ]
          ..answerText = desc ? 'من الأكبر للأصغر' : 'من الأصغر للأكبر';
    }
    return g;
  }
}
