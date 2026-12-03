import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/audio/sound.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';
import 'package:omega_app/features/voice_agent/presentation/memory_play_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:omega_app/features/voice_agent/domain/session_games.dart';
import 'package:omega_app/features/voice_agent/presentation/game_card.dart';

Game _choice() => Game(GameType.color)
  ..question = 'دوس على اللون الأحمر 🎨'
  ..options = const [
    GameOption('🔴', '🔴'),
    GameOption('🔵', '🔵'),
    GameOption('🟡', '🟡'),
  ]
  ..answer = '🔴'
  ..answerText = 'الأحمر';

class _Rec {
  final notes = <String>[];
  final results = <(bool, bool)>[];
  final reactions = <String>[];
}

Future<_Rec> _pump(WidgetTester tester, Game g,
    {Persona persona = Persona.kid}) async {
  final r = _Rec();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      soundServiceProvider.overrideWithValue(SoundService(() => false)),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: GameCard(
            game: g,
            persona: persona,
            onTell: r.notes.add,
            onResult: (ok, first) => r.results.add((ok, first)),
            onReaction: r.reactions.add,
          ),
        ),
      ),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 100));
  return r;
}

void main() {
  testWidgets('launch note carries the secret answer and the judge rule',
      (tester) async {
    final r = await _pump(tester, _choice());
    expect(r.notes.length, 1);
    expect(r.notes.first, contains('الإجابة الصحيحة (سر'));
    expect(r.notes.first, contains('الأحمر'));
    expect(r.notes.first, contains('التطبيق هو اللي بيصحّح'));
  });

  testWidgets('right on the first try reports (ok, first)', (tester) async {
    final r = await _pump(tester, _choice());
    await tester.tap(find.byKey(const ValueKey('opt-0')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(r.results, [(true, true)]);
    expect(r.reactions, ['happy']);
    // a second tap after finishing is ignored
    await tester.tap(find.byKey(const ValueKey('opt-1')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(r.results.length, 1);
  });

  testWidgets('one wrong then right is ok but not first; wrong sends a hint note',
      (tester) async {
    final r = await _pump(tester, _choice());
    await tester.tap(find.byKey(const ValueKey('opt-1')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(r.results, isEmpty);
    expect(r.notes.length, 2);
    expect(r.notes.last, contains('قربت جدًا')); // kid wording
    await tester.tap(find.byKey(const ValueKey('opt-0')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(r.results, [(true, false)]);
  });

  testWidgets('two wrong taps fail the game and reveal the right option',
      (tester) async {
    final r = await _pump(tester, _choice());
    await tester.tap(find.byKey(const ValueKey('opt-1')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('opt-2')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(r.results, [(false, false)]);
    expect(r.reactions.last, 'sad');
  });

  testWidgets('match: pairs flip back after 800 ms and a full match wins',
      (tester) async {
    final g = Game(GameType.match)
      ..question = 'q'
      ..cards = const ['🍎', '🍌', '🍌', '🍎']
      ..answerText = 'x';
    final r = await _pump(tester, g);
    await tester.tap(find.byKey(const ValueKey('card-0'))); // 🍎
    await tester.tap(find.byKey(const ValueKey('card-1'))); // 🍌 mismatch
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('🍌'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('🍌'), findsNothing); // flipped back
    await tester.tap(find.byKey(const ValueKey('card-0')));
    await tester.tap(find.byKey(const ValueKey('card-3')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('card-1')));
    await tester.tap(find.byKey(const ValueKey('card-2')));
    await tester.pump(const Duration(milliseconds: 100));
    // one mistake out of 2 pairs: still counts as a clean win (<= pairs)
    expect(r.results, [(true, true)]);
  });

  testWidgets('order: wrong taps count, three mistakes fail, in order wins',
      (tester) async {
    Game mk() => Game(GameType.order)
      ..question = 'q'
      ..sequence = const [1, 2, 3]
      ..options = const [
        GameOption('3', 3),
        GameOption('1', 1),
        GameOption('2', 2),
      ]
      ..answerText = 'x';
    var r = await _pump(tester, mk());
    await tester.tap(find.byKey(const ValueKey('opt-1'))); // 1
    await tester.tap(find.byKey(const ValueKey('opt-2'))); // 2
    await tester.tap(find.byKey(const ValueKey('opt-0'))); // 3
    await tester.pump(const Duration(milliseconds: 100));
    expect(r.results, [(true, true)]);

    await tester.pumpWidget(const SizedBox());
    r = await _pump(tester, mk());
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('opt-0'))); // 3 first: wrong
      await tester.pump(const Duration(milliseconds: 600));
    }
    expect(r.results, [(false, false)]);
  });

  testWidgets('vanish: preview first, options only after the hold time',
      (tester) async {
    final g = Game(GameType.vanish)
      ..question = 'افتكر'
      ..question2 = 'إيه اللي اختفى؟'
      ..preview = '🔑 👓 ☕'
      ..after = '🔑 ☕'
      ..hold = 2000
      ..options = const [GameOption('👓', '👓'), GameOption('📱', '📱')]
      ..answer = '👓'
      ..answerText = '👓';
    final r = await _pump(tester, g, persona: Persona.adult);
    expect(find.byKey(const ValueKey('opt-0')), findsNothing);
    expect(find.text('🔑 👓 ☕'), findsOneWidget);
    expect(r.notes.single, contains('بص كويس'));
    await tester.pump(const Duration(milliseconds: 2100));
    expect(find.byKey(const ValueKey('opt-0')), findsOneWidget);
    expect(find.text('🔑 ☕'), findsOneWidget);
    expect(find.text('إيه اللي اختفى؟'), findsOneWidget);
    expect(r.notes.length, 2);
    expect(r.notes.last, contains('إيه اللي اختفى'));
    await tester.tap(find.byKey(const ValueKey('opt-0')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(r.results, [(true, true)]);
  });

  testWidgets('panel: tabs switch the category and a game can be picked',
      (tester) async {
    var cat = 'memory';
    GameType? picked;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (c, set) => GamePanel(
            persona: Persona.kid,
            category: cat,
            selected: picked,
            title: 'Pick',
            onCategory: (v) => set(() => cat = v),
            onPick: (t) => set(() => picked = t),
          ),
        ),
      ),
    ));
    expect(find.byKey(const ValueKey('game-vanish')), findsOneWidget);
    expect(find.byKey(const ValueKey('game-count')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('cat-numbers')));
    await tester.pump();
    expect(find.byKey(const ValueKey('game-count')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('game-math')));
    await tester.pump();
    expect(picked, GameType.math);
  });

  testWidgets('the call screen still lays out on a small phone (idle state)',
      (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        soundServiceProvider.overrideWithValue(SoundService(() => false)),
      ],
      child: MaterialApp(
        theme: AppTheme.build(ViewMode.self, const Locale('en')),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MemoryPlayScreen(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('game-panel')), findsNothing); // not connected
  });
}
