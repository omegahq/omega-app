import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';
import 'package:omega_app/features/exercise/presentation/exercise_play_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(WidgetTester tester,
    {Map<String, Object> prefs = const {}}) async {
  tester.view.physicalSize = const Size(1100, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(sp)],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.build(ViewMode.self, const Locale('en')),
      home: const ExercisePlayScreen(),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _advance(WidgetTester t, int ms) async {
  for (var i = 0; i < ms; i += 100) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('countdown shows the big number and the label, then the HUD',
      (t) async {
    await _pump(t);
    expect(find.byKey(const Key('countdownNum')), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Get ready to start'), findsOneWidget);
    await _advance(t, 900);
    expect(find.text('2'), findsOneWidget);
    await _advance(t, 3600);
    expect(find.byKey(const Key('countdownNum')), findsNothing);
    expect(find.byKey(const Key('hudRound')), findsOneWidget);
    expect(find.text('1/8'), findsOneWidget);
    expect(find.byKey(const Key('hudScore')), findsOneWidget);
    expect(find.byKey(const Key('exitBtn')), findsOneWidget);
    expect(find.byKey(const Key('pip0')), findsOneWidget);
    expect(find.byKey(const Key('pip7')), findsOneWidget);
    expect(find.byKey(const Key('statusText')), findsOneWidget);
    // memory game is the default: the ring timer is up
    expect(find.byKey(const Key('memTimer')), findsOneWidget);
  });

  testWidgets('memory timer ends and the choices and counter appear',
      (t) async {
    await _pump(t);
    await _advance(t, 4300);
    await _advance(t, 14000);
    expect(find.byKey(const Key('memTimer')), findsNothing);
    expect(find.byKey(const Key('memCounter')), findsOneWidget);
    expect(find.text('0/1'), findsOneWidget);
    expect(find.text('PICK THE MISSING ONES'), findsOneWidget);
  });

  testWidgets('attention: reminder chip, shapes spawn, hit and miss end the game',
      (t) async {
    final n = DateTime.now();
    final today = '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
    await _pump(t, prefs: {
      'omega_workout_date': today,
      'omega_workout_queue':
          '[{"key":"attention","minutes":10,"rank":1,"done":false}]',
    });
    await _advance(t, 4300);
    expect(find.byKey(const Key('attnReminder')), findsOneWidget);
    expect(find.text('Watch carefully...'), findsOneWidget);
    await _advance(t, 1000);
    expect(find.byKey(const Key('attnShape')), findsWidgets);
    // shapes disappear on their own after about 1.8 s, none are tapped
    await _advance(t, 30000);
    expect(find.byKey(const Key('attnShape')), findsNothing);
    expect(
        find.byKey(const Key('gameOverWin')).evaluate().length +
            find.byKey(const Key('gameOverLose')).evaluate().length,
        1);
  });

  testWidgets('reasoning: ring timer, question card, options, Question N',
      (t) async {
    final n = DateTime.now();
    final today = '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
    await _pump(t, prefs: {
      'omega_workout_date': today,
      'omega_workout_queue':
          '[{"key":"reasoning","minutes":10,"rank":1,"done":false}]',
    });
    await _advance(t, 4300);
    expect(find.byKey(const Key('reasoningTimer')), findsOneWidget);
    expect(find.byKey(const Key('reasoningCard')), findsOneWidget);
    expect(find.byKey(const Key('reasoningText')), findsOneWidget);
    expect(find.text('Question 1'), findsOneWidget);
    expect(find.text('Watch carefully...'), findsNothing);
    for (var i = 0; i < 4; i++) {
      expect(find.byKey(Key('reasoningOpt$i')), findsOneWidget);
    }
    // answer: the round advances and the status moves to Question 2
    await t.tap(find.byKey(const Key('reasoningOpt0')));
    await _advance(t, 1300);
    expect(find.text('Question 2'), findsOneWidget);
    expect(find.byKey(const Key('reasoningOpt0')), findsOneWidget);
  });

  testWidgets('problem: badge, title, attempts dots, banner then hints',
      (t) async {
    final n = DateTime.now();
    final today = '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
    await _pump(t, prefs: {
      'omega_workout_date': today,
      'omega_workout_queue':
          '[{"key":"problem","minutes":10,"rank":1,"done":false}]',
    });
    await _advance(t, 4300);
    expect(find.byKey(const Key('problemCard')), findsOneWidget);
    expect(find.byKey(const Key('problemBadge')), findsOneWidget);
    expect(find.byKey(const Key('problemBlank')), findsOneWidget);
    expect(find.text('What comes next?'), findsOneWidget);
    expect(find.text('Attempts'), findsOneWidget);
    expect(find.text('Question 1'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      expect(find.byKey(Key('attemptDot$i')), findsOneWidget);
    }
    expect(find.byKey(const Key('tryBanner')), findsNothing);
    final opts = find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key as ValueKey<String>).value.startsWith('problemOpt'));
    expect(opts, findsNWidgets(4));
    // tap options until one is wrong; a right pick advances the round
    var wrong = 0;
    for (var i = 0; i < 4 && wrong < 2; i++) {
      final f = opts.at(i);
      await t.tap(f);
      await _advance(t, 300);
      if (find.text('Question 2').evaluate().isNotEmpty) break;
      wrong++;
      if (wrong == 1) {
        expect(find.byKey(const Key('tryBanner')), findsOneWidget);
        expect(find.byKey(const Key('hint1')), findsNothing);
      } else {
        expect(find.byKey(const Key('tryBanner')), findsNothing);
        expect(find.byKey(const Key('hint1')), findsOneWidget);
        expect(find.text('HINT 1'), findsOneWidget);
      }
    }
  });

  testWidgets('visual: instruction, target card, square options, Question N',
      (t) async {
    final n = DateTime.now();
    final today = '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
    await _pump(t, prefs: {
      'omega_workout_date': today,
      'omega_workout_queue':
          '[{"key":"visual","minutes":10,"rank":1,"done":false}]',
    });
    await _advance(t, 4300);
    expect(find.byKey(const Key('visualInstr')), findsOneWidget);
    expect(find.text('Which option matches the target?'), findsOneWidget);
    expect(find.text('TARGET'), findsOneWidget);
    expect(find.byKey(const Key('visualTargetCard')), findsOneWidget);
    expect(find.text('Question 1'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      final sz = t.getSize(find.byKey(Key('visualOpt$i')));
      expect((sz.width - sz.height).abs() < 0.5, isTrue);
    }
    await t.tap(find.byKey(const Key('visualOpt0')));
    await _advance(t, 1500);
    expect(find.text('Question 2'), findsOneWidget);
  });
}
