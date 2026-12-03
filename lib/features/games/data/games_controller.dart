import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/prefs.dart';
import '../../profile/data/profile_controller.dart';

class GamesProgress {
  const GamesProgress({this.levels = const {}, this.best = const {}, this.xp = 0});
  final Map<String, int> levels;
  final Map<String, int> best;
  final int xp;

  int levelOf(String id) => levels[id] ?? 1;
}

/// Per-person game level and XP (prototype omega_games_state / omega_games_xp,
/// both keyed by getPersonKey). Games are for fun: nothing here feeds the
/// assessment, the skill scores or the weekly trend.
class GamesController extends Notifier<GamesProgress> {
  String get _person => ref.read(profileProvider).currentPersonId ?? 'me';
  String get _stateKey => 'omega_games_state_$_person';
  String get _xpKey => 'omega_games_xp_$_person';

  @override
  GamesProgress build() {
    // Rebuild (and reload) when the active person changes.
    final person = ref.watch(profileProvider.select((p) => p.currentPersonId)) ?? 'me';
    final prefs = ref.read(sharedPrefsProvider);
    final levels = <String, int>{};
    final best = <String, int>{};
    try {
      final raw = prefs.getString('omega_games_state_$person');
      if (raw != null) {
        (jsonDecode(raw) as Map<String, dynamic>).forEach((k, v) {
          final m = v as Map<String, dynamic>;
          levels[k] = (m['level'] as num?)?.toInt() ?? 1;
          best[k] = (m['best'] as num?)?.toInt() ?? levels[k]!;
        });
      }
    } catch (_) {}
    return GamesProgress(levels: levels, best: best, xp: prefs.getInt('omega_games_xp_$person') ?? 0);
  }

  /// A win at [level]: unlocks level + 1 and adds [xp].
  void recordWin(String id, int level, int xp) {
    final levels = {...state.levels, id: level + 1};
    final best = {...state.best};
    best[id] = level + 1 > (best[id] ?? 0) ? level + 1 : best[id]!;
    state = GamesProgress(levels: levels, best: best, xp: state.xp + xp);
    final prefs = ref.read(sharedPrefsProvider);
    prefs.setString(
      _stateKey,
      jsonEncode({
        for (final e in levels.entries) e.key: {'level': e.value, 'best': best[e.key] ?? e.value}
      }),
    );
    prefs.setInt(_xpKey, state.xp);
  }
}

final gamesProvider =
    NotifierProvider<GamesController, GamesProgress>(GamesController.new);
