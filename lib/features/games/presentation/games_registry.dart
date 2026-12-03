import 'package:material_ui/material_ui.dart';

import 'game_host.dart';
import 'impl/focus_games.dart';
import 'impl/memory_games.dart';

typedef GameBuilder = Widget Function(GameHost host);

/// Game id -> widget. A game id from kGames that is missing here is not
/// implemented in this build and openGame() refuses it.
final Map<String, GameBuilder> kGameBuilders = {
  'match': (h) => MemoryMatchGame(host: h),
  'numbers': (h) => VanishingNumbersGame(host: h),
  'colors': (h) => ColorChainGame(host: h),
  'tiles': (h) => TilePuzzleGame(host: h),
  'speed': (h) => QuickTapGame(host: h),
};
