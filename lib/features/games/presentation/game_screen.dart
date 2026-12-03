import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/omega_tokens.dart';
import '../../../core/widgets/level_up_toast.dart';
import '../../profile/data/profile_controller.dart';
import '../../profile/domain/models.dart';
import '../data/games_controller.dart';
import '../domain/game_defs.dart';
import 'game_host.dart';
import 'games_registry.dart';

/// Opens the full-screen game for [id] (prototype openGame). Returns false
/// when the game is not implemented in this build.
bool openGame(BuildContext context, String id) {
  final def = gameById(id);
  if (def == null || !kGameBuilders.containsKey(id)) return false;
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => GameScreen(def: def),
    ),
  );
  return true;
}

/// Kid pictures for children (age under 18, or a caregiver with people and no
/// age), adult pictures otherwise (prototype isKid()).
bool isKidProfile(ProfileState p) {
  final age = p.currentPerson?.age ?? p.age;
  if (age != null) return age < 18;
  return p.isCaregiver && p.persons.isNotEmpty;
}

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key, required this.def, this.rng});
  final GameDef def;

  /// Test seam: a seeded random source for the games.
  final Random? rng;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late int _level;
  int _round = 0;
  bool? _won;
  int _xp = 0;
  GameHost? _host;
  bool _arabic = false;

  @override
  void initState() {
    super.initState();
    _level = ref.read(gamesProvider).levelOf(widget.def.id);
  }

  @override
  void dispose() {
    _host?.dispose();
    super.dispose();
  }

  void _finish(bool win) {
    if (!mounted) return;
    var xp = 0;
    if (win) {
      xp = gameXp(_level);
      ref.read(gamesProvider.notifier).recordWin(widget.def.id, _level, xp);
      showLevelUpToast(context);
    }
    setState(() {
      _won = win;
      _xp = xp;
    });
  }

  void _again() {
    setState(() {
      if (_won == true) _level++;
      _won = null;
      _round++;
      _host?.dispose();
      _host = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    _arabic = Localizations.localeOf(context).languageCode == 'ar';
    final def = widget.def;
    final host = _host ??= GameHost(level: _level, arabic: _arabic, onEnd: _finish, rng: widget.rng);
    final kid = isKidProfile(ref.watch(profileProvider));
    return Scaffold(
      backgroundColor: OmegaPalette.bg,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
                  child: Row(
                    children: [
                      IconButton(
                        key: const Key('gameClose'),
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: OmegaPalette.border),
                        ),
                        icon: const Icon(Icons.close, size: 18, color: OmegaPalette.navy),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          def.title(_arabic),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: OmegaPalette.navy),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: OmegaPalette.purple.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '${host.t('Level ', 'المستوى ')}$_level',
                          key: const Key('gameLevel'),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: OmegaPalette.purple),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: KeyedSubtree(
                          key: ValueKey('$_level-$_round'),
                          child: kGameBuilders[def.id]!(host),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_won != null)
            Positioned.fill(
              child: _ResultPopup(
                win: _won!,
                level: _level,
                xp: _xp,
                kid: kid,
                host: host,
                onAgain: _again,
                onBack: () => Navigator.of(context).pop(),
              ),
            ),
        ],
      ),
    );
  }
}

/// Win / lose card over a dimmed screen (prototype #gRes). The picture is the
/// same avatar set the memory-companion uses; two clapping frames alternate.
class _ResultPopup extends StatefulWidget {
  const _ResultPopup({
    required this.win,
    required this.level,
    required this.xp,
    required this.kid,
    required this.host,
    required this.onAgain,
    required this.onBack,
  });
  final bool win;
  final int level;
  final int xp;
  final bool kid;
  final GameHost host;
  final VoidCallback onAgain;
  final VoidCallback onBack;

  @override
  State<_ResultPopup> createState() => _ResultPopupState();
}

class _ResultPopupState extends State<_ResultPopup> {
  Timer? _flip;
  int _frame = 0;

  @override
  void initState() {
    super.initState();
    if (widget.win) {
      _flip = Timer.periodic(const Duration(milliseconds: 380), (_) {
        if (mounted) setState(() => _frame ^= 1);
      });
    }
  }

  @override
  void dispose() {
    _flip?.cancel();
    super.dispose();
  }

  String get _asset {
    final set = widget.kid ? 'kid' : 'adult';
    if (!widget.win) return 'assets/avatars/${set}_sad.jpg';
    return 'assets/avatars/${set}_clap_${_frame + 1}.jpg';
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.host.t;
    final win = widget.win;
    return ColoredBox(
      color: const Color(0xFF0F172A).withValues(alpha: 0.55),
      child: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 200,
                height: 200,
                child: Image.asset(
                  _asset,
                  key: const Key('gameResultImage'),
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  errorBuilder: (_, __, ___) => Center(
                    child: Text(win ? '👏' : '💜', style: const TextStyle(fontSize: 90)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                win ? t('Great job! 👏', 'أحسنت! 👏') : t('Try again 💜', 'حاول تاني 💜'),
                key: const Key('gameResultTitle'),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: OmegaPalette.navy),
              ),
              const SizedBox(height: 8),
              Text(
                win
                    ? '+${widget.xp} XP · ${t('Level ${widget.level + 1} unlocked', 'فتحت المستوى ${widget.level + 1}')}'
                    : t('You can do it!', 'إنتي/إنت تقدر!'),
                style: const TextStyle(fontSize: 13, color: OmegaPalette.slate),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('gameAgain'),
                  onPressed: widget.onAgain,
                  child: Text(win ? t('Next level', 'المستوى الجاي') : t('Retry', 'حاول تاني')),
                ),
              ),
              TextButton(
                key: const Key('gameBack'),
                onPressed: widget.onBack,
                child: Text(t('Back to home', 'رجوع للرئيسية')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
