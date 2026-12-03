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

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1100, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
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
}
