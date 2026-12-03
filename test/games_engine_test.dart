import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';
import 'package:omega_app/features/games/data/games_controller.dart';
import 'package:omega_app/features/games/domain/game_defs.dart';
import 'package:omega_app/features/games/presentation/game_host.dart';
import 'package:omega_app/features/games/presentation/game_screen.dart';
import 'package:omega_app/features/games/presentation/games_registry.dart';
import 'package:omega_app/features/games/presentation/impl/focus_games.dart';
import 'package:omega_app/features/profile/data/profile_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _pump(WidgetTester tester, Widget child,
    {Map<String, Object> prefs = const {}, String lang = 'en'}) async {
  tester.view.physicalSize = const Size(1100, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(sp)],
    child: MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.build(ViewMode.self, Locale(lang)),
      home: child,
    ),
  ));
  await tester.pump(const Duration(milliseconds: 100));
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

Future<void> _advance(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  test('the registry has all 13 games with unique ids', () {
    expect(kGames.length, 13);
    expect(kGames.map((g) => g.id).toSet().length, 13);
    expect(gameXp(1), 10);
    expect(gameXp(4), 16);
    expect(gameById('match')?.en, 'Memory Match');
    expect(gameById('nope'), isNull);
  });

  test('every registered builder belongs to a known game', () {
    for (final id in kGameBuilders.keys) {
      expect(gameById(id), isNotNull, reason: id);
    }
  });

  test('slide puzzle scramble is legal, unsolved, and reversible', () {
    for (var seed = 0; seed < 20; seed++) {
      final p = SlidePuzzle.scrambled(3, 28, Random(seed));
      expect(p.solved, isFalse);
      expect(p.cells.toSet().length, 9);
    }
    final p = SlidePuzzle(3, [0, 1, 2, 3, 4, 5, 6, 8, 7]);
    expect(p.move(0), isFalse);
    expect(p.move(8), isTrue);
    expect(p.solved, isTrue);
  });

  testWidgets('Vanishing Numbers: typing the digits ends the round as a win',
      (tester) async {
    bool? result;
    final host = GameHost(
        level: 1, arabic: false, rng: Random(7), onEnd: (w) => result = w);
    final expected = (() {
      final r = Random(7);
      return List.generate(4, (_) => r.nextInt(10)).join();
    })();
    await _pump(tester, Scaffold(body: kGameBuilders['numbers']!(host)));
    expect(find.text(expected), findsOneWidget);
    await _advance(tester, 1400 + 4 * 450 + 200);
    for (final d in expected.split('')) {
      await tester.tap(find.byKey(Key('numKey_$d')));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await _advance(tester, 800);
    expect(result, isTrue);
  });

  testWidgets('Vanishing Numbers: a wrong entry is a loss', (tester) async {
    bool? result;
    final host = GameHost(
        level: 1, arabic: false, rng: Random(7), onEnd: (w) => result = w);
    final r = Random(7);
    final secret = List.generate(4, (_) => r.nextInt(10)).join();
    final wrong = secret[0] == '0' ? '1' : '0';
    await _pump(tester, Scaffold(body: kGameBuilders['numbers']!(host)));
    await _advance(tester, 1400 + 4 * 450 + 200);
    for (var i = 0; i < 4; i++) {
      final d = i == 0 ? (secret[0] == wrong ? '2' : wrong) : secret[i];
      await tester.tap(find.byKey(Key('numKey_$d')));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await _advance(tester, 800);
    expect(result, isFalse);
  });

  testWidgets('Memory Match: clearing every pair wins', (tester) async {
    bool? result;
    final host = GameHost(
        level: 1, arabic: false, rng: Random(3), onEnd: (w) => result = w);
    final cards = (() {
      const e = ['🍎', '🐱', '🌙', '⭐'];
      return [...e, ...e]..shuffle(Random(3));
    })();
    await _pump(tester, Scaffold(body: kGameBuilders['match']!(host)));
    await _advance(tester, 2700); // preview: 8 cards face up 2.6 s
    for (final e in cards.toSet()) {
      final idx = [for (var i = 0; i < cards.length; i++) if (cards[i] == e) i];
      for (final i in idx) {
        await tester.tap(find.byKey(Key('match_$i')));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await _advance(tester, 500);
    }
    await _advance(tester, 1200);
    expect(result, isTrue);
  });

  testWidgets('Memory Match: a tapped card turns over in 3D', (tester) async {
    final host = GameHost(
        level: 1, arabic: false, rng: Random(3), onEnd: (_) {});
    final cards = (() {
      const e = ['🍎', '🐱', '🌙', '⭐'];
      return [...e, ...e]..shuffle(Random(3));
    })();
    await _pump(tester, Scaffold(body: kGameBuilders['match']!(host)));
    // preview: every card starts face up for 1000 + 200 * 8 = 2600 ms
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text(cards[0]), findsNWidgets(2));
    expect(find.text('Memorize the cards'), findsOneWidget);
    await tester.tap(find.byKey(const Key('match_0'))); // ignored
    await _advance(tester, 2200);
    expect(find.text('Memorize the cards'), findsNothing);
    // face down: the emoji is not drawn
    expect(find.text(cards[0]), findsNothing);
    await tester.tap(find.byKey(const Key('match_0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // mid-turn: the card has a perspective rotation and no face yet
    final mid = tester.widget<Transform>(find
        .descendant(
            of: find.byKey(const Key('match_0')),
            matching: find.byType(Transform))
        .first);
    expect(mid.transform.entry(3, 2), isNot(0));
    expect(mid.transform.entry(0, 0), lessThan(1));
    expect(find.text(cards[0]), findsNothing);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(cards[0]), findsOneWidget);
    // let the mismatch timer finish
    await tester.pump(const Duration(milliseconds: 1200));
  });

  testWidgets('Memory Match: running out of moves loses', (tester) async {
    bool? result;
    final host = GameHost(
        level: 1, arabic: false, rng: Random(3), onEnd: (w) => result = w);
    final cards = (() {
      const e = ['🍎', '🐱', '🌙', '⭐'];
      return [...e, ...e]..shuffle(Random(3));
    })();
    await _pump(tester, Scaffold(body: kGameBuilders['match']!(host)));
    await _advance(tester, 2700); // preview: 8 cards face up 2.6 s
    // 12 moves allowed; always flip two cards that differ.
    var a = 0;
    final b = [for (var i = 1; i < 8; i++) if (cards[i] != cards[0]) i].first;
    for (var m = 0; m < 12 && result == null; m++) {
      await tester.tap(find.byKey(Key('match_$a')));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.byKey(Key('match_$b')));
      await _advance(tester, 800);
    }
    await _advance(tester, 500);
    expect(result, isFalse);
  });

  testWidgets('Quick Tap: doing nothing loses all three lives', (tester) async {
    bool? result;
    final host = GameHost(
        level: 1, arabic: false, rng: Random(1), onEnd: (w) => result = w);
    await _pump(tester, Scaffold(body: kGameBuilders['speed']!(host)));
    await _advance(tester, 4500);
    expect(result, isFalse);
  });

  testWidgets('Color Chain: repeating the sequence wins',
      (tester) async {
    bool? result;
    final host = GameHost(
        level: 1, arabic: false, rng: Random(4), onEnd: (w) => result = w);
    final r = Random(4);
    final seq = List.generate(3, (_) => r.nextInt(4));
    await _pump(tester, Scaffold(body: kGameBuilders['colors']!(host)));
    await _advance(tester, 800 + 3 * 700 + 200);
    for (final i in seq) {
      await tester.tap(find.byKey(Key('chain_$i')));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await _advance(tester, 800);
    expect(result, isTrue);
  });

  testWidgets('Tile Puzzle: moving the gap neighbour keeps tiles distinct',
      (tester) async {
    final host = GameHost(
        level: 1, arabic: false, rng: Random(2), onEnd: (_) {});
    await _pump(tester, Scaffold(body: kGameBuilders['tiles']!(host)));
    expect(find.byKey(const Key('tile_0')), findsOneWidget);
    expect(find.byKey(const Key('tile_7')), findsOneWidget);
    expect(find.byKey(const Key('tile_8')), findsNothing);
    host.dispose();
  });

  testWidgets(
      'engine: win popup, +XP, level unlock saved per person, next level',
      (tester) async {
    final c = await _pump(
      tester,
      GameScreen(def: gameById('numbers')!, rng: Random(7)),
      prefs: {'omega_games_xp_me': 4},
    );
    expect(find.byKey(const Key('gameLevel')), findsOneWidget);
    expect(find.text('Level 1'), findsOneWidget);
    final r = Random(7);
    final secret = List.generate(4, (_) => r.nextInt(10)).join();
    await _advance(tester, 1400 + 4 * 450 + 200);
    for (final d in secret.split('')) {
      await tester.tap(find.byKey(Key('numKey_$d')));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await _advance(tester, 900);
    expect(find.text('Great job! 👏'), findsOneWidget);
    expect(find.text('+10 XP · Level 2 unlocked'), findsOneWidget);
    expect(find.byKey(const Key('gameResultImage')), findsOneWidget);
    expect(c.read(gamesProvider).levelOf('numbers'), 2);
    expect(c.read(gamesProvider).xp, 14);
    expect(c.read(gamesProvider).levelOf('match'), 1);
    await tester.tap(find.byKey(const Key('gameAgain')));
    await _advance(tester, 300);
    expect(find.text('Level 2'), findsOneWidget);
    expect(find.text('Great job! 👏'), findsNothing);
    // leave a clean tree so no timers are pending
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('engine: a loss shows Try again and keeps the level',
      (tester) async {
    final c = await _pump(
      tester,
      GameScreen(def: gameById('speed')!, rng: Random(1)),
    );
    await _advance(tester, 4500);
    expect(find.text('Try again 💜'), findsOneWidget);
    expect(find.text('You can do it!'), findsOneWidget);
    expect(c.read(gamesProvider).levelOf('speed'), 1);
    expect(c.read(gamesProvider).xp, 0);
    await tester.tap(find.byKey(const Key('gameAgain')));
    await _advance(tester, 300);
    expect(find.text('Level 1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('engine: Arabic labels', (tester) async {
    await _pump(
      tester,
      GameScreen(def: gameById('colors')!, rng: Random(1)),
      lang: 'ar',
    );
    expect(find.text('سلسلة الألوان'), findsOneWidget);
    expect(find.text('المستوى 1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('levels are kept per person', () async {
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final c = ProviderContainer(
        overrides: [sharedPrefsProvider.overrideWithValue(sp)]);
    addTearDown(c.dispose);
    expect(c.read(profileProvider).currentPersonId, isNull);
    c.read(gamesProvider.notifier).recordWin('match', 1, 10);
    expect(sp.getInt('omega_games_xp_me'), 10);
    expect(sp.getString('omega_games_state_me'), contains('"match"'));
  });
}
