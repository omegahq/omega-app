import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// What a game gets from the engine: the level, a random source, the language
/// and a timer bag the engine cancels when a round ends or the screen closes
/// (prototype tm()/clr()).
class GameHost {
  GameHost({
    required this.level,
    required this.arabic,
    required void Function(bool win) onEnd,
    Random? rng,
  })  : rng = rng ?? Random(),
        _onEnd = onEnd;

  final int level;
  final bool arabic;
  final Random rng;
  final void Function(bool win) _onEnd;
  final List<Timer> _timers = [];
  bool _over = false;

  bool get over => _over;

  String t(String en, String ar) => arabic ? ar : en;
  int rnd(int n) => rng.nextInt(n);
  List<T> shuf<T>(Iterable<T> a) => [...a]..shuffle(rng);

  Timer after(int ms, VoidCallback f) {
    final tm = Timer(Duration(milliseconds: ms), () {
      if (!_over) f();
    });
    _timers.add(tm);
    return tm;
  }

  Timer every(int ms, VoidCallback f) {
    final tm = Timer.periodic(Duration(milliseconds: ms), (_) {
      if (!_over) f();
    });
    _timers.add(tm);
    return tm;
  }

  void cancelAll() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  /// Ends the round once: stops every timer and tells the engine.
  void end(bool win) {
    if (_over) return;
    cancelAll();
    _over = true;
    _onEnd(win);
  }

  void dispose() {
    _over = true;
    cancelAll();
  }
}
