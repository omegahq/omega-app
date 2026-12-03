import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/omega_tokens.dart';
import '../../home/presentation/widgets/home_cards.dart';
import '../data/games_controller.dart';
import '../domain/game_defs.dart';
import 'game_screen.dart';

/// The six games on the home grid (prototype: match, pattern, hunt, math,
/// stroop, recall).
const kHomeGameIds = ['match', 'pattern', 'hunt', 'math', 'stroop', 'recall'];

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _lvl(BuildContext c, int n) => _ar(c) ? 'مستوى $n' : 'Level $n';

/// "Other Games" section at the end of the home screen: a 2-column grid of
/// gradient cards plus "View All Games (13)", which opens the Games Hub.
/// Games are for fun and never touch the assessment or progress.
class GamesSection extends ConsumerWidget {
  const GamesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(gamesProvider);
    final ar = _ar(context);
    final t = context.tokens;
    final games = [for (final id in kHomeGameIds) gameById(id)!];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        SectionHead(title: ar ? 'ألعاب أخرى 🎮' : 'Other Games 🎮'),
        const SizedBox(height: 14),
        GridView.count(
          key: const Key('gamesGrid'),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final g in games)
              _GameCard(
                def: g,
                level: progress.levelOf(g.id),
                onTap: () => openGame(context, g.id),
              ),
          ],
        ),
        const SizedBox(height: 10),
        InkWell(
          key: const Key('gamesViewAll'),
          borderRadius: t.rMd,
          onTap: () => showGamesHub(context),
          child: Container(
            padding: const EdgeInsets.all(12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: OmegaPalette.purple.withValues(alpha: 0.08),
              borderRadius: t.rMd,
              border: Border.all(
                  width: 1.5, color: OmegaPalette.purple.withValues(alpha: 0.25)),
            ),
            child: Text(
              '${ar ? 'شوف كل الألعاب' : 'View All Games'} (${kGames.length})',
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: OmegaPalette.purple),
            ),
          ),
        ),
      ],
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.def, required this.level, required this.onTap});
  final GameDef def;
  final int level;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GestureDetector(
      key: Key('gameCard_${def.id}'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: def.gradient,
          borderRadius: t.rXl,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.14),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(def.emoji, style: const TextStyle(fontSize: 32, height: 1)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(def.title(_ar(context)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                const SizedBox(height: 2),
                Text(_lvl(context, level),
                    style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.92))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The Games Hub bottom sheet: all 13 games grouped Memory / Focus / Speed /
/// Logic, each with its one-line description and current level.
void showGamesHub(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    // Opens at half the screen; dragging the list up grows the sheet to 92%
    // before the list itself scrolls.
    builder: (sheet) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.5,
      minChildSize: 0.35,
      maxChildSize: 0.92,
      builder: (_, controller) => _GamesHub(
        controller: controller,
        onPick: (id) {
          Navigator.of(sheet).pop();
          openGame(context, id);
        },
      ),
    ),
  );
}

class _GamesHub extends ConsumerWidget {
  const _GamesHub({required this.onPick, required this.controller});
  final void Function(String id) onPick;
  final ScrollController controller;

  static const _cats = [
    (GameCat.memory, 'Memory', 'الذاكرة'),
    (GameCat.focus, 'Focus', 'التركيز'),
    (GameCat.speed, 'Speed', 'السرعة'),
    (GameCat.logic, 'Logic', 'المنطق'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(gamesProvider);
    final ar = _ar(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(),
      child: ListView(
        key: const Key('gamesHub'),
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(ar ? 'ركن الألعاب' : 'Games Hub',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: OmegaPalette.navy)),
              ),
              IconButton(
                key: const Key('gamesHubClose'),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, size: 18, color: OmegaPalette.navy),
              ),
            ],
          ),
          Text(
            ar
                ? 'للتسلية بس. مش بتأثر على تقدمك.'
                : "Just for fun. Doesn't affect your progress.",
            style: const TextStyle(fontSize: 12, color: OmegaPalette.slate),
          ),
          for (final c in _cats) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 14, 2, 8),
              child: Text(ar ? c.$3 : c.$2,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: OmegaPalette.slate)),
            ),
            for (final g in kGames.where((g) => g.cat == c.$1))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  key: Key('hubRow_${g.id}'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onPick(g.id),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(width: 1.5, color: OmegaPalette.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: g.gradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(g.emoji, style: const TextStyle(fontSize: 22)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.title(ar),
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: OmegaPalette.navy)),
                              Text(
                                  '${g.desc(ar)} · ${_lvl(context, progress.levelOf(g.id))}',
                                  style: const TextStyle(
                                      fontSize: 11, color: OmegaPalette.slate)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
