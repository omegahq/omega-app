import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/omega_tokens.dart';
import '../game_host.dart';
import 'common.dart';

const _matchEmoji = ['🍎', '🐱', '🌙', '⭐', '🌸', '🚗', '🎈', '🍋'];

/// Memory Match: pairs = min(3 + level, 8); moves allowed = pairs * 2 + 4.
class MemoryMatchGame extends StatefulWidget {
  const MemoryMatchGame({super.key, required this.host});
  final GameHost host;

  @override
  State<MemoryMatchGame> createState() => _MemoryMatchGameState();
}

class _MemoryMatchGameState extends State<MemoryMatchGame> {
  late final int n = min(3 + widget.host.level, 8);
  late final int limit = n * 2 + 4;
  late final List<String> cards = widget.host
      .shuf([..._matchEmoji.take(n), ..._matchEmoji.take(n)]);
  final Set<int> _open = {};
  final Set<int> _ok = {};
  final Set<int> _gone = {};
  int _moves = 0;
  int _done = 0;
  bool _lock = false;

  /// All cards start face up so the player can memorise them; they turn
  /// down after 1000 ms + 200 ms per card (8 cards 2.6 s, 16 cards 4.2 s).
  late final int previewMs = 1000 + cards.length * 200;
  bool _preview = true;

  @override
  void initState() {
    super.initState();
    widget.host.after(previewMs, () {
      if (mounted) setState(() => _preview = false);
    });
  }

  void _tap(int i) {
    if (_preview || _lock || _open.contains(i) || _ok.contains(i)) return;
    final h = widget.host;
    setState(() => _open.add(i));
    if (_open.length < 2) return;
    _moves++;
    _lock = true;
    final pair = _open.toList();
    final a = pair[0], b = pair[1];
    _open.clear();
    setState(() {});
    if (cards[a] == cards[b]) {
      setState(() {
        _ok.addAll([a, b]);
      });
      _lock = false;
      h.after(420, () => setState(() => _gone.addAll([a, b])));
      if (++_done == n) {
        h.after(950, () => h.end(true));
      } else if (_moves >= limit) {
        h.after(950, () => h.end(false));
      }
    } else {
      // keep both shown until the flip back
      setState(() => _open.addAll([a, b]));
      h.after(700, () {
        setState(() => _open.clear());
        _lock = false;
        if (_moves >= limit) h.end(false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.host;
    return Column(
      children: [
        GInfo(_preview
            ? h.t('Memorize the cards', 'احفظ البطاقات')
            : '${h.t('Moves', 'الحركات')} $_moves/$limit'),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 4,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var i = 0; i < cards.length; i++)
              Visibility(
                visible: !_gone.contains(i),
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: GestureDetector(
                  key: Key('match_$i'),
                  onTap: () => _tap(i),
                  child: FlipCard(
                    faceUp: _preview || _open.contains(i) || _ok.contains(i),
                    // face down: the gradient back, nothing shown
                    back: Container(
                      decoration: BoxDecoration(
                        gradient: context.tokens.accentGradient,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(width: 2, color: Colors.transparent),
                      ),
                    ),
                    // face up: the emoji, green once matched
                    front: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _ok.contains(i)
                            ? OmegaPalette.success.withValues(alpha: 0.15)
                            : OmegaPalette.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          width: 2,
                          color: _ok.contains(i)
                              ? OmegaPalette.success
                              : OmegaPalette.purple,
                        ),
                      ),
                      child: Text(cards[i],
                          style: const TextStyle(fontSize: 28)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Vanishing Numbers: show min(3 + level, 9) digits, hide them, type them back.
class VanishingNumbersGame extends StatefulWidget {
  const VanishingNumbersGame({super.key, required this.host});
  final GameHost host;

  @override
  State<VanishingNumbersGame> createState() => _VanishingNumbersGameState();
}

class _VanishingNumbersGameState extends State<VanishingNumbersGame> {
  late final int n = min(3 + widget.host.level, 9);
  late final String secret =
      List.generate(n, (_) => widget.host.rnd(10)).join();
  String _typed = '';
  bool _typing = false;
  bool _locked = false;
  bool _reveal = false;

  @override
  void initState() {
    super.initState();
    widget.host.after(1400 + n * 450, () => setState(() => _typing = true));
  }

  void _key(String k) {
    if (_locked) return;
    setState(() {
      if (k == '⌫') {
        if (_typed.isNotEmpty) _typed = _typed.substring(0, _typed.length - 1);
      } else if (_typed.length < n) {
        _typed += k;
      }
    });
    if (_typed.length == n) {
      setState(() {
        _locked = true;
        _reveal = true;
      });
      final win = _typed == secret;
      widget.host.after(600, () => widget.host.end(win));
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.host;
    final shown = !_typing || _reveal
        ? secret
        : _typed + '_' * (n - _typed.length);
    return Column(
      children: [
        GInfo(_typing
            ? h.t('Type what you saw', 'اكتب اللي شفته')
            : h.t('Memorize the numbers', 'احفظ الأرقام')),
        const SizedBox(height: 16),
        Text(
          shown,
          key: const Key('numbersDisplay'),
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w800,
            letterSpacing: 6,
            color: OmegaPalette.primary,
            fontFeatures: [const FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 16),
        if (_typing)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.5,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final k in ['1', '2', '3', '4', '5', '6', '7', '8', '9', '⌫', '0'])
                  OutlinedButton(
                    key: Key('numKey_$k'),
                    onPressed: () => _key(k),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: OmegaPalette.card,
                      foregroundColor: OmegaPalette.navy,
                      side: BorderSide(width: 1.5, color: OmegaPalette.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(k, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
