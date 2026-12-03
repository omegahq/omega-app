import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/sound.dart';
import '../../../core/theme/omega_tokens.dart';
import '../data/game_notes.dart';
import '../domain/session_games.dart';

bool _isArabic(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

/// One playable game inside the companion call (the prototype's `launchGame`
/// body). It tells the companion what happens through [onTell] and reports the
/// result once through [onResult]; the parent updates stars and level and ends
/// the game.
class GameCard extends ConsumerStatefulWidget {
  const GameCard({
    super.key,
    required this.game,
    required this.persona,
    required this.onTell,
    required this.onResult,
    required this.onReaction,
  });

  final Game game;
  final Persona persona;
  final void Function(String note) onTell;
  final void Function(bool ok, bool first) onResult;

  /// 'happy' or 'sad', for the avatar.
  final void Function(String kind) onReaction;

  @override
  ConsumerState<GameCard> createState() => _GameCardState();
}

class _GameCardState extends ConsumerState<GameCard> {
  static const _ok = 1, _bad = 2;

  late final GameNotes _notes = GameNotes(widget.persona);
  final _timers = <Timer>[];
  final _state = <int, int>{}; // option index -> _ok / _bad
  int _tries = 0, _next = 0, _mistakes = 0;
  bool _finished = false;
  bool _previewing = false;

  // match
  final _open = <int>[];
  final _matched = <int>{};

  Game get g => widget.game;

  @override
  void initState() {
    super.initState();
    if (g.type == GameType.vanish) {
      _previewing = true;
      WidgetsBinding.instance
          .addPostFrameCallback((_) => widget.onTell(_notes.vanishPreview(g)));
      _timers.add(Timer(Duration(milliseconds: g.hold), () {
        if (!mounted) return;
        setState(() => _previewing = false);
        widget.onTell(_notes.vanishAsk(g));
      }));
    } else {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => widget.onTell(_notes.launch(g)));
    }
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  void _later(Duration d, VoidCallback f) => _timers.add(Timer(d, () {
        if (mounted) f();
      }));

  void _sound(SoundId id) => ref.read(soundServiceProvider).play(id);

  void _finish(bool ok, bool first) {
    if (_finished) return;
    setState(() => _finished = true);
    if (ok) {
      _sound(SoundId.correct);
      widget.onReaction('happy');
    } else {
      widget.onReaction('sad');
    }
    widget.onResult(ok, first);
  }

  void _tap(int i) {
    if (_finished || _previewing) return;
    if (_state[i] == _ok || _state[i] == _bad) return;
    final o = g.options[i];
    if (g.type == GameType.order) {
      if (o.value == g.sequence[_next]) {
        setState(() => _state[i] = _ok);
        _next++;
        if (_next >= g.sequence.length) _finish(true, _mistakes == 0);
      } else {
        _mistakes++;
        _sound(SoundId.wrong);
        setState(() => _state[i] = _bad);
        _later(const Duration(milliseconds: 500),
            () => setState(() => _state.remove(i)));
        if (_mistakes >= 3) _finish(false, false);
      }
      return;
    }
    if (o.value == g.answer) {
      setState(() => _state[i] = _ok);
      _finish(true, _tries == 0);
      return;
    }
    _tries++;
    _sound(SoundId.wrong);
    widget.onReaction('sad');
    setState(() => _state[i] = _bad);
    if (_tries >= 2) {
      setState(() {
        for (var k = 0; k < g.options.length; k++) {
          if (g.options[k].value == g.answer) _state[k] = _ok;
        }
      });
      _finish(false, false);
    } else {
      widget.onTell(_notes.wrongTap());
    }
  }

  void _tapCard(int i) {
    if (_finished || _matched.contains(i) || _open.contains(i) || _open.length >= 2) {
      return;
    }
    setState(() => _open.add(i));
    if (_open.length < 2) return;
    final x = _open[0], y = _open[1];
    if (g.cards[x] == g.cards[y]) {
      setState(() {
        _matched..add(x)..add(y);
        _open.clear();
      });
      if (_matched.length == g.cards.length) {
        _finish(true, _mistakes <= g.cards.length ~/ 2);
      }
    } else {
      _mistakes++;
      _sound(SoundId.wrong);
      _later(const Duration(milliseconds: 800), () => setState(_open.clear));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = _isArabic(context);
    final cat = categoryOf(widget.persona, g.type);
    final tint = Color(cat.color);
    final title = (g.question2 != null && !_previewing) ? g.question2! : g.question;
    final showLine =
        g.type == GameType.vanish ? (_previewing ? g.preview! : g.after!) : g.show;
    return Container(
      key: const ValueKey('game-card'),
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tint.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('${cat.icon} ${ar ? cat.ar : cat.en}',
            style: TextStyle(
                color: tint.withValues(alpha: 0.95),
                fontSize: 11,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(title,
            key: const ValueKey('game-question'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
        if (showLine.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(showLine,
              key: const ValueKey('game-show'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 26, height: 1.3)),
        ],
        const SizedBox(height: 10),
        if (!_previewing) _grid(tint),
      ]),
    );
  }

  Widget _grid(Color tint) {
    if (g.type == GameType.match) {
      return Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
        for (var i = 0; i < g.cards.length; i++)
          _tile(
            key: ValueKey('card-$i'),
            text: (_open.contains(i) || _matched.contains(i)) ? g.cards[i] : '❓',
            state: _matched.contains(i) ? _ok : 0,
            size: 54,
            onTap: () => _tapCard(i),
          ),
      ]);
    }
    return Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
      for (var i = 0; i < g.options.length; i++)
        _tile(
          key: ValueKey('opt-$i'),
          text: g.options[i].text,
          state: _state[i] ?? 0,
          size: g.small ? 44 : 60,
          wide: g.wide,
          onTap: () => _tap(i),
        ),
    ]);
  }

  Widget _tile({
    required Key key,
    required String text,
    required int state,
    required double size,
    bool wide = false,
    required VoidCallback onTap,
  }) {
    final color = switch (state) {
      _ok => OmegaPalette.success,
      _bad => OmegaPalette.error,
      _ => Colors.white,
    };
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minWidth: size, minHeight: size),
        padding: EdgeInsets.symmetric(horizontal: wide ? 14 : 4, vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: state == 0 ? 0.14 : 0.35),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: state == 0 ? Colors.white.withValues(alpha: 0.25) : color,
              width: 2),
        ),
        child: Text(text,
            style: TextStyle(
                color: Colors.white,
                fontSize: wide ? 14 : (size < 50 ? 20 : 26),
                fontWeight: wide ? FontWeight.w700 : FontWeight.w400)),
      ),
    );
  }
}

/// The always-visible picker under the call: category tabs and the games of
/// the selected category (`renderPanel` in the prototype).
class GamePanel extends StatelessWidget {
  const GamePanel({
    super.key,
    required this.persona,
    required this.category,
    required this.selected,
    required this.title,
    required this.onCategory,
    required this.onPick,
  });

  final Persona persona;
  final String category;
  final GameType? selected;
  final String title;
  final ValueChanged<String> onCategory;
  final ValueChanged<GameType> onPick;

  @override
  Widget build(BuildContext context) {
    final ar = _isArabic(context);
    final cat = gameCategories.firstWhere((c) => c.id == category);
    final tint = Color(cat.color);
    return Container(
      key: const ValueKey('game-panel'),
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 8),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(title,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 11.5,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Row(children: [
          for (final c in gameCategories)
            Expanded(
              child: GestureDetector(
                key: ValueKey('cat-${c.id}'),
                onTap: () => onCategory(c.id),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: c.id == category
                        ? Color(c.color).withValues(alpha: 0.35)
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: c.id == category
                            ? Color(c.color)
                            : Colors.transparent,
                        width: 1.5),
                  ),
                  child: Column(children: [
                    Text(c.icon, style: const TextStyle(fontSize: 16)),
                    Text(ar ? c.ar : c.en,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
          for (final t in categoryGames[persona]![category]!)
            GestureDetector(
              key: ValueKey('game-${t.name}'),
              onTap: () => onPick(t),
              child: Container(
                width: 92,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                decoration: BoxDecoration(
                  color: selected == t
                      ? tint.withValues(alpha: 0.4)
                      : Colors.white.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: selected == t ? tint : Colors.white.withValues(alpha: 0.18),
                      width: 1.5),
                ),
                child: Column(children: [
                  Text(gameInfo[t]!.icon, style: const TextStyle(fontSize: 22)),
                  const SizedBox(height: 2),
                  Text(ar ? gameInfo[t]!.ar : gameInfo[t]!.en,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
        ]),
      ]),
    );
  }
}

/// The star counter in the call's top bar.
class StarBadge extends StatelessWidget {
  const StarBadge({super.key, required this.stars});
  final int stars;

  @override
  Widget build(BuildContext context) => Container(
        key: const ValueKey('star-badge'),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: OmegaPalette.warning.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('⭐', style: TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text('$stars',
              style: const TextStyle(
                  color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800)),
        ]),
      );
}
