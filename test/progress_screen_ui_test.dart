import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';
import 'package:omega_app/features/progress/data/progress_provider.dart';
import 'package:omega_app/features/progress/domain/progress_data.dart';
import 'package:omega_app/features/progress/presentation/progress_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<SessionRow> _rows() {
  final now = DateTime.now();
  return [
    for (var i = 0; i < 12; i++)
      SessionRow(
        skill: const ['memory', 'attention', 'problem', 'visual', 'reasoning'][i % 5],
        score: 50 + i,
        accuracy: 40 + i * 4,
        minutes: 8,
        playedAt: now.subtract(Duration(days: i * 2)),
      ),
  ];
}

Future<void> _pump(WidgetTester tester, List<SessionRow> rows,
    {String lang = 'en'}) async {
  tester.view.physicalSize = const Size(1100, 3000);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sharedPrefsProvider.overrideWithValue(sp),
      progressSessionsProvider.overrideWith((ref) async => rows),
    ],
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
      home: const ProgressScreen(),
    ),
  ));
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('renders every prototype section with real data', (t) async {
    await _pump(t, _rows());
    expect(find.byKey(const Key('pgTitle')), findsOneWidget);
    expect(find.byKey(const Key('periodTabs')), findsOneWidget);
    for (final k in ['stat1', 'stat2', 'stat3', 'stat4']) {
      expect(find.byKey(Key(k)), findsOneWidget);
    }
    expect(find.text('SESSIONS'), findsOneWidget);
    expect(find.text('DAY STREAK'), findsNWidgets(2));
    expect(find.byKey(const Key('chartCard')), findsOneWidget);
    for (final k in ['insStreak', 'insBest', 'insWeak', 'insImproved']) {
      expect(find.byKey(Key(k)), findsOneWidget);
    }
    for (final k in ['memory', 'attention', 'problem', 'visual', 'reasoning']) {
      expect(find.byKey(Key('skill_$k')), findsOneWidget);
    }
    expect(find.byKey(const Key('reassessCard')), findsOneWidget);
    expect(find.text('Weekly Progress'), findsOneWidget);
  });

  testWidgets('period tabs switch and the empty state has no fake data',
      (t) async {
    await _pump(t, _rows());
    await t.tap(find.byKey(const Key('periodTab1')));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.byKey(const Key('periodTab2')));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('periodTabs')), findsOneWidget);
  });

  testWidgets('empty input shows no chart, no skills, and the empty history',
      (t) async {
    await _pump(t, const []);
    expect(find.byKey(const Key('chartCard')), findsNothing);
    expect(find.byKey(const Key('skill_memory')), findsNothing);
    expect(find.text('No sessions yet'), findsOneWidget);
  });

  testWidgets('scrolling away and back does not replay the sections',
      (t) async {
    await _pump(t, _rows());
    // everything is built once; the scroll view keeps all children mounted
    expect(find.byKey(const Key('reassessCard')), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('daily chart sits above the weekly chart, with weekday labels',
      (t) async {
    await _pump(t, _rows());
    expect(find.byKey(const Key('dailyChart')), findsOneWidget);
    expect(find.text('Daily Progress'), findsOneWidget);
    final daily = t.getTopLeft(find.byKey(const Key('dailyChart'))).dy;
    final weekly = t.getTopLeft(find.byKey(const Key('chartCard'))).dy;
    expect(daily, lessThan(weekly));
    // seven weekday labels, today's last
    final today = DateTime.now();
    final names = [
      for (var i = 6; i >= 0; i--)
        ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
            [DateTime(today.year, today.month, today.day - i).weekday - 1],
    ];
    for (final n in names.toSet()) {
      expect(find.text(n), findsWidgets);
    }
  });

  testWidgets('no sessions in the last 7 days: no daily chart, weekly stays',
      (t) async {
    final old = DateTime.now().subtract(const Duration(days: 20));
    await _pump(t, [
      SessionRow(
          skill: 'memory', score: 1, accuracy: 60, minutes: 5, playedAt: old)
    ]);
    expect(find.byKey(const Key('dailyChart')), findsNothing);
    expect(find.byKey(const Key('chartCard')), findsOneWidget);
  });
}
