import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/omega_tokens.dart';
import '../game_host.dart';
import 'common.dart';

/// Light Grid: tiles light up, then go dark; tap the ones that were lit.
/// 3x3 below level 4, 4x4 from level 4. Two wrong taps lose.
class LightGridGame extends StatefulWidget {
  const LightGridGame({super.key, required this.host});
  final GameHost host;

  @override
  State<LightGridGame> createState() => _LightGridGameState();
}

class _LightGridGameState extends State<LightGridGame> {
  late final int n = widget.host.level < 4 ? 3 : 4;
  late final int total = n * n;
  late final int k = min(2 + widget.host.level, total ~/ 2);
  late final Set<int> targets =
      widget.host.shuf(List.generate(total, (i) => i)).take(k).toSet();
  final Set<int> _lit = {};
  final Set<int> _bad = {};
  int _lives = 2;
  int _found = 0;
  bool _go = false;

  @override
  void initState() {
    super.initState();
    _lit.addAll(targets);
    widget.host.after(900 + k * 450, () {
      setState(() {
        _lit.clear();
        _go = true;
      });
    });
  }

  void _tap(int i) {
    if (!_go || _lit.contains(i)) return;
    final h = widget.host;
    if (targets.contains(i)) {
      setState(() => _lit.add(i));
      if (++_found == k) {
        _go = false;
        h.after(500, () => h.end(true));
      }
    } else {
      setState(() {
        _lives--;
        _bad.add(i);
      });
      h.after(350, () => setState(() => _bad.remove(i)));
      if (_lives <= 0) {
        _go = false;
        h.after(450, () => h.end(false));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.host;
    return Column(
      children: [
        GInfo(_go
            ? '${h.t('Tap them!', 'دوس عليهم!')} ${'❤️' * max(_lives, 0)}'
            : h.t('Watch the lit tiles…', 'راقب المربعات…')),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: GridView.count(
            crossAxisCount: n,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < total; i++)
                GTile(
                  key: Key('grid_$i'),
                  color: _bad.contains(i)
                      ? OmegaPalette.error.withValues(alpha: 0.5)
                      : OmegaPalette.border,
                  gradient: _lit.contains(i) ? kLitGradient : null,
                  scale: _lit.contains(i) ? 1.04 : 1,
                  onTap: () => _tap(i),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Number Hunt: tap 1, 2, 3 ... in order before the clock runs out.
/// Grid is 3x3, 4x4 from level 2, 5x5 from level 4. Time = cells * 2 + 6 s.
class NumberHuntGame extends StatefulWidget {
  const NumberHuntGame({super.key, required this.host});
  final GameHost host;

  @override
  State<NumberHuntGame> createState() => _NumberHuntGameState();
}

class _NumberHuntGameState extends State<NumberHuntGame> {
  late final int n = widget.host.level < 2 ? 3 : widget.host.level < 4 ? 4 : 5;
  late final int total = n * n;
  late final List<int> order =
      widget.host.shuf(List.generate(total, (i) => i + 1));
  late int left = total * 2 + 6;
  int _next = 1;

  @override
  void initState() {
    super.initState();
    widget.host.every(1000, () {
      setState(() => left--);
      if (left <= 0) widget.host.end(false);
    });
  }

  void _tap(int v) {
    if (v != _next) return;
    setState(() => _next++);
    if (_next > total) widget.host.after(300, () => widget.host.end(true));
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.host;
    return Column(
      children: [
        GInfo('⏱ ${left}s · ${h.t('Find', 'دوّر على')} ${min(_next, total)}'),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: GridView.count(
            crossAxisCount: n,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final v in order)
                GTile(
                  key: Key('hunt_$v'),
                  color: v < _next
                      ? OmegaPalette.success.withValues(alpha: 0.22)
                      : OmegaPalette.border,
                  onTap: () => _tap(v),
                  child: Text(
                    '$v',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: v < _next ? OmegaPalette.success : OmegaPalette.navy,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
