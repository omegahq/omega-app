import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/audio/sound.dart';
import '../../../../core/l10n/gen/app_localizations.dart';
import '../../../../core/theme/omega_tokens.dart';
import '../exercise_play_screen.dart';

const _emojiPool = [
  '🍎', '🐱', '🚗', '🌳', '⭐', '🎵', '📚', '⚽',
  '🎈', '🌸', '🔑', '💡', '🎨', '🐟', '🍕', '🌈',
];

const _rounds = [
  (gridCount: 4, cols: 2, hide: 1, time: 5),
  (gridCount: 6, cols: 3, hide: 2, time: 5),
  (gridCount: 6, cols: 3, hide: 2, time: 4),
  (gridCount: 8, cols: 4, hide: 2, time: 4),
  (gridCount: 8, cols: 4, hide: 3, time: 4),
  (gridCount: 8, cols: 4, hide: 3, time: 3),
  (gridCount: 12, cols: 4, hide: 4, time: 3),
  (gridCount: 12, cols: 4, hide: 5, time: 3),
];

/// Port of the MEMORY MATCH game: memorize the grid, then pick the hidden
/// items from a choice row.
class MemoryGame extends ConsumerStatefulWidget {
  const MemoryGame({super.key, required this.state, required this.onRound});
  final PlayState state;
  final void Function(bool success) onRound;

  @override
  ConsumerState<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends ConsumerState<MemoryGame> {
  final _rng = Random();
  late List<String> gridItems;
  late Set<int> hiddenIndices;
  late List<String> targetItems;
  late List<String> choices;
  final selected = <String>{};
  late int targetCount;
  late int memorizeTime;
  bool memorizing = true;
  bool evaluated = false;
  Timer? _timer;
  int secondsLeft = 0;

  PlayState get s => widget.state;

  @override
  void initState() {
    super.initState();
    _build();
    _startMemorize();
  }

  void _build() {
    final config = _rounds[min(s.currentIdx, _rounds.length - 1)];
    final pool = [..._emojiPool]..shuffle(_rng);
    gridItems = pool.sublist(0, config.gridCount);
    final indices = [for (var i = 0; i < config.gridCount; i++) i]
      ..shuffle(_rng);
    hiddenIndices = indices.sublist(0, config.hide).toSet();
    targetItems = [for (final i in hiddenIndices) gridItems[i]];
    final distractors = pool.where((e) => !gridItems.contains(e)).toList();
    choices = [
      ...targetItems,
      ...distractors.sublist(0, max(2, config.hide + 1)),
    ]..shuffle(_rng);
    targetCount = config.hide;
    memorizeTime = config.time;
    s.locked = true;
  }

  void _startMemorize() {
    secondsLeft = memorizeTime;
    _timer = Timer.periodic(const Duration(seconds: 1), (tm) {
      if (!mounted) return tm.cancel();
      setState(() => secondsLeft--);
      // Quiet tick over the last three seconds of the memorize window.
      if (secondsLeft <= 3 && secondsLeft > 0) {
        ref.read(soundServiceProvider).play(SoundId.tick);
      }
      if (secondsLeft <= 0) {
        tm.cancel();
        setState(() {
          memorizing = false;
          s.locked = false;
          s.statusMain = AppLocalizations.of(context).plYourTurn;
        });
      }
    });
  }

  void _tap(String emoji) {
    if (s.locked || evaluated) return;
    setState(() {
      if (selected.contains(emoji)) {
        selected.remove(emoji);
      } else if (selected.length < targetCount) {
        selected.add(emoji);
      }
    });
    if (selected.length == targetCount) _evaluate();
  }

  Future<void> _evaluate() async {
    evaluated = true;
    s.locked = true;
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    final success = selected.length == targetCount &&
        selected.every(targetItems.contains);
    ref
        .read(soundServiceProvider)
        .play(success ? SoundId.correct : SoundId.wrong);
    setState(() => s.statusMain =
        success ? AppLocalizations.of(context).plCorrect : AppLocalizations.of(context).plWrong);
    widget.onRound(success);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final config = _rounds[min(s.currentIdx, _rounds.length - 1)];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        if (memorizing)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: CircularProgressIndicator(
                      value: secondsLeft / memorizeTime,
                      strokeWidth: 4,
                      color: OmegaPalette.primary,
                      backgroundColor: OmegaPalette.border,
                    ),
                  ),
                  Text('$secondsLeft',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
        GridView.count(
          crossAxisCount: config.cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.6,
          children: [
            for (var i = 0; i < gridItems.length; i++)
              Container(
                decoration: BoxDecoration(
                  color: OmegaPalette.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: OmegaPalette.border),
                ),
                alignment: Alignment.center,
                child: !memorizing && hiddenIndices.contains(i)
                    ? const Icon(Icons.question_mark_rounded,
                        color: OmegaPalette.border)
                    : Text(gridItems[i], style: const TextStyle(fontSize: 28)),
              ),
          ],
        ),
        if (!memorizing) ...[
          const SizedBox(height: 14),
          Text(l.plPickMissing,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: OmegaPalette.slate)),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final emoji in choices)
                GestureDetector(
                  onTap: () => _tap(emoji),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: selected.contains(emoji)
                          ? OmegaPalette.primary.withValues(alpha: 0.12)
                          : OmegaPalette.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: evaluated &&
                                selected.contains(emoji) &&
                                targetItems.contains(emoji)
                            ? OmegaPalette.success
                            : evaluated &&
                                    selected.contains(emoji) &&
                                    !targetItems.contains(emoji)
                                ? OmegaPalette.error
                                : selected.contains(emoji)
                                    ? OmegaPalette.primary
                                    : OmegaPalette.border,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(emoji, style: const TextStyle(fontSize: 24)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text('${l.plSelectedLabel} ${selected.length}/$targetCount',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: OmegaPalette.slate)),
        ],
      ],
    );
  }
}
