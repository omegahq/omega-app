import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/omega_tokens.dart';
import '../game_host.dart';
import 'common.dart';

const _chain = [
  Color(0xFFEF4444),
  Color(0xFF3B82F6),
  Color(0xFF22C55E),
  Color(0xFFFBBF24),
];

/// Color Chain: watch 2 + level flashes, repeat them.
class ColorChainGame extends StatefulWidget {
  const ColorChainGame({super.key, required this.host});
  final GameHost host;

  @override
  State<ColorChainGame> createState() => _ColorChainGameState();
}

class _ColorChainGameState extends State<ColorChainGame> {
  late final int n = 2 + widget.host.level;
  late final List<int> seq = List.generate(n, (_) => widget.host.rnd(4));
  int _lit = -1;
  int _p = 0;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    final h = widget.host;
    for (var k = 0; k < n; k++) {
      h.after(800 + k * 700, () => _flash(seq[k]));
    }
    h.after(800 + n * 700, () => setState(() => _ready = true));
  }

  void _flash(int i) {
    setState(() => _lit = i);
    widget.host.after(380, () {
      if (_lit == i) setState(() => _lit = -1);
    });
  }

  void _tap(int i) {
    if (!_ready) return;
    final h = widget.host;
    _flash(i);
    if (i != seq[_p]) {
      _ready = false;
      h.after(450, () => h.end(false));
      return;
    }
    if (++_p == n) {
      _ready = false;
      h.after(500, () => h.end(true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.host;
    return Column(
      children: [
        GInfo(_ready ? h.t('Your turn!', 'دورك!') : h.t('Watch…', 'راقب…')),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < 4; i++)
                Opacity(
                  opacity: _lit == i ? 1 : 0.45,
                  child: GTile(
                    key: Key('chain_$i'),
                    color: _chain[i],
                    radius: 22,
                    scale: _lit == i ? 1.06 : 1,
                    onTap: () => _tap(i),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Pure sliding-puzzle helpers (kept separate so they can be unit tested).
class SlidePuzzle {
  SlidePuzzle(this.n, List<int> cells)
      : cells = [...cells],
        assert(cells.length == n * n);

  final int n;

  /// cells[position] = tile value; the blank is value n*n-1.
  final List<int> cells;

  int get blank => cells.indexOf(n * n - 1);
  bool get solved {
    for (var i = 0; i < cells.length; i++) {
      if (cells[i] != i) return false;
    }
    return true;
  }

  bool adjacentToBlank(int pos) {
    final b = blank;
    final dr = (b ~/ n - pos ~/ n).abs(), dc = (b % n - pos % n).abs();
    return dr + dc == 1;
  }

  /// Moves the tile at [pos] into the blank. False when it is not adjacent.
  bool move(int pos) {
    if (!adjacentToBlank(pos)) return false;
    final b = blank;
    final v = cells[pos];
    cells[pos] = cells[b];
    cells[b] = v;
    return true;
  }

  /// A solvable shuffle: [steps] random legal moves from the solved board,
  /// never ending solved.
  static SlidePuzzle scrambled(int n, int steps, Random rng) {
    final p = SlidePuzzle(n, List.generate(n * n, (i) => i));
    var last = -1;
    void walk(int k) {
      for (var i = 0; i < k; i++) {
        final b = p.blank;
        final r = b ~/ n, c = b % n;
        final opts = <int>[
          if (r > 0) b - n,
          if (r < n - 1) b + n,
          if (c > 0) b - 1,
          if (c < n - 1) b + 1,
        ]..remove(last);
        final m = opts[rng.nextInt(opts.length)];
        last = b;
        p.move(m);
      }
    }

    walk(steps);
    while (p.solved) {
      walk(2);
    }
    return p;
  }
}

/// Tile Puzzle: 3x3 below level 3, 4x4 from level 3; time = tiles * 9 + 30 s.
/// Tap a tile next to the gap, or swipe it toward the gap.
class TilePuzzleGame extends StatefulWidget {
  const TilePuzzleGame({super.key, required this.host});
  final GameHost host;

  @override
  State<TilePuzzleGame> createState() => _TilePuzzleGameState();
}

class _TilePuzzleGameState extends State<TilePuzzleGame> {
  late final int n = widget.host.level < 3 ? 3 : 4;
  late final SlidePuzzle puzzle = SlidePuzzle.scrambled(
      n, 20 + widget.host.level * 8, widget.host.rng);
  late int left = n * n * 9 + 30;
  bool _won = false;

  @override
  void initState() {
    super.initState();
    widget.host.every(1000, () {
      setState(() => left--);
      if (left <= 0) widget.host.end(false);
    });
  }

  void _move(int value) {
    if (_won) return;
    final pos = puzzle.cells.indexOf(value);
    if (!puzzle.move(pos)) return;
    setState(() {});
    if (puzzle.solved) {
      _won = true;
      widget.host.after(350, () => widget.host.end(true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final blankValue = n * n - 1;
    return Column(
      children: [
        GInfo('⏱ ${left}s'),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: AspectRatio(
            aspectRatio: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: OmegaPalette.navy.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
              ),
              child: LayoutBuilder(builder: (context, c) {
                final cell = c.maxWidth / n;
                return Stack(
                  children: [
                    for (var v = 0; v < blankValue; v++)
                      AnimatedPositioned(
                        key: Key('tile_$v'),
                        duration: const Duration(milliseconds: 180),
                        left: (puzzle.cells.indexOf(v) % n) * cell,
                        top: (puzzle.cells.indexOf(v) ~/ n) * cell,
                        width: cell,
                        height: cell,
                        child: GestureDetector(
                          onTap: () => _move(v),
                          onPanEnd: (d) => _move(v),
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: context.tokens.brandGradient,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: OmegaPalette.primary.withValues(alpha: 0.25),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Text(
                                '${v + 1}',
                                style: const TextStyle(
                                    fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

/// Quick Tap: tap the lit tile before it moves. Goal = 6 + level * 2 hits,
/// 3 lives, the tile stays lit max(1000 - level * 90, 450) ms.
class QuickTapGame extends StatefulWidget {
  const QuickTapGame({super.key, required this.host});
  final GameHost host;

  @override
  State<QuickTapGame> createState() => _QuickTapGameState();
}

class _QuickTapGameState extends State<QuickTapGame> {
  late final int goal = 6 + widget.host.level * 2;
  late final int showMs = max(1000 - widget.host.level * 90, 450);
  int _score = 0;
  int _lives = 3;
  int _cur = -1;
  Timer? _timeout;

  @override
  void initState() {
    super.initState();
    widget.host.after(700, _next);
  }

  void _next() {
    if (_score >= goal) return widget.host.end(true);
    if (_lives <= 0) return widget.host.end(false);
    int i;
    do {
      i = widget.host.rnd(9);
    } while (i == _cur);
    setState(() => _cur = i);
    _timeout = widget.host.after(showMs, () {
      setState(() => _lives--);
      _next();
    });
  }

  void _tap(int i) {
    final h = widget.host;
    if (i == _cur) {
      _timeout?.cancel();
      setState(() {
        _score++;
        _cur = -1;
      });
      h.after(150, _next);
    } else {
      setState(() => _lives--);
      if (_lives <= 0) {
        _timeout?.cancel();
        h.after(200, () => h.end(false));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          GInfo('$_score/$goal   ${'❤️' * max(_lives, 0)}'),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var i = 0; i < 9; i++)
                  GTile(
                    key: Key('tap_$i'),
                    color: OmegaPalette.border,
                    gradient: _cur == i ? kFireGradient : null,
                    scale: _cur == i ? 1.05 : 1,
                    onTap: () => _tap(i),
                  ),
              ],
            ),
          ),
        ],
      );
}
