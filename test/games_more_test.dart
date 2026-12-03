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
import 'package:omega_app/features/games/domain/game_defs.dart';
import 'package:omega_app/features/games/presentation/game_host.dart';
import 'package:omega_app/features/games/presentation/games_registry.dart';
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


String _optText(WidgetTester t, int i) => t
    .widget<Text>(find.descendant(
        of: find.byKey(Key('opt_$i')), matching: find.byType(Text)))
    .data!;

/// Plays a quiz game: each step asks [pick] for the option index to tap.
Future<bool?> _playQuiz(WidgetTester tester, GameHost host, bool? Function() res,
    int? Function() pick,
    {int rounds = 14}) async {
  for (var r = 0; r < rounds && res() == null; r++) {
    final i = pick();
    if (i != null) {
      await tester.tap(find.byKey(Key('opt_$i')), warnIfMissed: false);
    }
    await _advance(tester, 900);
  }
  await _advance(tester, 300);
  return res();
}

void main() {
  testWidgets('all 13 games are registered', (tester) async {
    for (final g in kGames) {
      expect(kGameBuilders.containsKey(g.id), isTrue, reason: g.id);
    }
  });

  testWidgets('Math Sprint: right answers win, wrong answers lose',
      (tester) async {
    bool? result;
    final host = GameHost(level: 1, arabic: false, rng: Random(5), onEnd: (w) => result = w);
    await _pump(tester, Scaffold(body: kGameBuilders['math']!(host)));
    final win = await _playQuiz(tester, host, () => result, () {
      final m = RegExp(r'^(\d+) ([+−×]) (\d+)$')
          .firstMatch(find.byType(Text).evaluate().map((e) => (e.widget as Text).data ?? '').firstWhere((d) => RegExp(r'^\d+ [+−×] \d+$').hasMatch(d)))!;
      final x = int.parse(m[1]!), y = int.parse(m[3]!);
      final v = switch (m[2]) { '+' => x + y, '−' => x - y, _ => x * y };
      for (var i = 0; i < 4; i++) {
        if (_optText(tester, i) == '$v') return i;
      }
      return null;
    });
    expect(win, isTrue);

    bool? lost;
    final host2 = GameHost(level: 1, arabic: false, rng: Random(5), onEnd: (w) => lost = w);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, Scaffold(body: kGameBuilders['math']!(host2)));
    final l = await _playQuiz(tester, host2, () => lost, () {
      final d = find.byType(Text).evaluate().map((e) => (e.widget as Text).data ?? '').firstWhere((d) => RegExp(r'^\d+ [+−×] \d+$').hasMatch(d));
      final m = RegExp(r'^(\d+) ([+−×]) (\d+)$').firstMatch(d)!;
      final x = int.parse(m[1]!), y = int.parse(m[3]!);
      final v = switch (m[2]) { '+' => x + y, '−' => x - y, _ => x * y };
      for (var i = 0; i < 4; i++) {
        if (_optText(tester, i) != '$v') return i;
      }
      return null;
    });
    expect(l, isFalse);
  });

  testWidgets('Number Pattern: next number in the run wins', (tester) async {
    bool? result;
    final host = GameHost(level: 1, arabic: false, rng: Random(2), onEnd: (w) => result = w);
    await _pump(tester, Scaffold(body: kGameBuilders['series']!(host)));
    final win = await _playQuiz(tester, host, () => result, () {
      final q = find.byType(Text).evaluate().map((e) => (e.widget as Text).data ?? '').firstWhere((d) => d.endsWith('· ?'));
      final t = q.replaceAll(' · ?', '').split(' · ').map(int.parse).toList();
      final next = t[3] + (t[1] - t[0]);
      for (var i = 0; i < 4; i++) {
        if (_optText(tester, i) == '$next') return i;
      }
      return null;
    });
    expect(win, isTrue);
  });

  testWidgets('Odd One Out: picking the different emoji wins', (tester) async {
    const groups = [
      ['🍎', '🍌', '🍇', '🍓', '🍒', '🍉'],
      ['🐱', '🐶', '🐰', '🦁', '🐼', '🐸'],
      ['🚗', '🚌', '🚲', '✈️', '🚀', '🚂'],
      ['⚽', '🏀', '🎾', '🏈', '🏐', '🎱'],
      ['🌹', '🌻', '🌷', '🌵', '🌴', '🍀'],
      ['👕', '👖', '👟', '🧢', '🧣', '🧤'],
    ];
    int gi(String e) => groups.indexWhere((g) => g.contains(e));
    bool? result;
    final host = GameHost(level: 1, arabic: false, rng: Random(9), onEnd: (w) => result = w);
    await _pump(tester, Scaffold(body: kGameBuilders['odd']!(host)));
    final win = await _playQuiz(tester, host, () => result, () {
      final e = [for (var i = 0; i < 4; i++) _optText(tester, i)];
      final counts = <int, int>{};
      for (final x in e) {
        counts[gi(x)] = (counts[gi(x)] ?? 0) + 1;
      }
      for (var i = 0; i < 4; i++) {
        if (counts[gi(e[i])] == 1) return i;
      }
      return null;
    });
    expect(win, isTrue);
  });

  testWidgets('Was It There?: shows the row, hides it, then asks', (tester) async {
    bool? result;
    final host = GameHost(level: 1, arabic: false, rng: Random(4), onEnd: (w) => result = w);
    await _pump(tester, Scaffold(body: kGameBuilders['recall']!(host)));
    // level 1: n = 3 emoji shown, 2 rounds to win
    String shown = '';
    for (var r = 0; r < 6 && result == null; r++) {
      shown = tester.widgetList<Text>(find.byType(Text)).firstWhere((t) => t.style?.fontSize == 44).data!;
      expect(find.text('Memorize them…'), findsOneWidget);
      await _advance(tester, 1400 + 3 * 700 + 100);
      expect(find.text('❓'), findsOneWidget);
      expect(find.text('Which one was there?'), findsOneWidget);
      int? idx;
      for (var i = 0; i < 4; i++) {
        if (shown.contains(_optText(tester, i))) idx = i;
      }
      await tester.tap(find.byKey(Key('opt_$idx')));
      await _advance(tester, 900);
    }
    expect(result, isTrue);
  });

  testWidgets('Quick Count: the count answer wins', (tester) async {
    bool? result;
    final host = GameHost(level: 1, arabic: false, rng: Random(6), onEnd: (w) => result = w);
    await _pump(tester, Scaffold(body: kGameBuilders['count']!(host)));
    for (var r = 0; r < 8 && result == null; r++) {
      final q = find.byType(Text).evaluate().map((e) => (e.widget as Text).data ?? '').firstWhere((d) => d.contains(' ') && !d.contains('/') && d.trim().isNotEmpty && !d.contains('Count'), orElse: () => '');
      final n = q.split(' ').length;
      expect(find.text('Count them fast!'), findsOneWidget);
      await _advance(tester, 1600 + n * 180 + 200);
      int? idx;
      for (var i = 0; i < 4; i++) {
        if (_optText(tester, i) == '$n') idx = i;
      }
      await tester.tap(find.byKey(Key('opt_$idx')));
      await _advance(tester, 900);
    }
    expect(result, isTrue);
  });

  testWidgets('Color Trick: the ink colour wins', (tester) async {
    bool? result;
    final host = GameHost(level: 1, arabic: false, rng: Random(8), onEnd: (w) => result = w);
    await _pump(tester, Scaffold(body: kGameBuilders['stroop']!(host)));
    final win = await _playQuiz(tester, host, () => result, () {
      final ink = tester.widget<Text>(find.byKey(const Key('stroopWord'))).style!.color!;
      for (var i = 0; i < 4; i++) {
        final box = tester.widget<Container>(find.descendant(
            of: find.byKey(Key('opt_$i')), matching: find.byType(Container)).last);
        if ((box.decoration as BoxDecoration).color == ink) return i;
      }
      return null;
    });
    expect(win, isTrue);
  });

  testWidgets('Light Grid: tapping the lit tiles wins; two wrong taps lose',
      (tester) async {
    bool? result;
    final host = GameHost(level: 1, arabic: false, rng: Random(3), onEnd: (w) => result = w);
    final targets = (List.generate(9, (i) => i)..shuffle(Random(3))).take(3).toList();
    await _pump(tester, Scaffold(body: kGameBuilders['pattern']!(host)));
    expect(find.text('Watch the lit tiles…'), findsOneWidget);
    await _advance(tester, 900 + 3 * 450 + 200);
    for (final i in targets) {
      await tester.tap(find.byKey(Key('grid_$i')));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await _advance(tester, 800);
    expect(result, isTrue);

    bool? lost;
    final host2 = GameHost(level: 1, arabic: false, rng: Random(3), onEnd: (w) => lost = w);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, Scaffold(body: kGameBuilders['pattern']!(host2)));
    await _advance(tester, 900 + 3 * 450 + 200);
    final wrong = [for (var i = 0; i < 9; i++) if (!targets.contains(i)) i].take(2);
    for (final i in wrong) {
      await tester.tap(find.byKey(Key('grid_$i')));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await _advance(tester, 800);
    expect(lost, isFalse);
  });

  testWidgets('Number Hunt: tapping 1 to 9 in order wins, the clock loses',
      (tester) async {
    bool? result;
    final host = GameHost(level: 1, arabic: false, rng: Random(1), onEnd: (w) => result = w);
    await _pump(tester, Scaffold(body: kGameBuilders['hunt']!(host)));
    await tester.tap(find.byKey(const Key('hunt_5')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Find 1'), findsOneWidget);
    for (var v = 1; v <= 9; v++) {
      await tester.tap(find.byKey(Key('hunt_$v')));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await _advance(tester, 500);
    expect(result, isTrue);

    bool? lost;
    final host2 = GameHost(level: 1, arabic: false, rng: Random(1), onEnd: (w) => lost = w);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, Scaffold(body: kGameBuilders['hunt']!(host2)));
    await _advance(tester, 25000);
    expect(lost, isFalse);
  });
}
