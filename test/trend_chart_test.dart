import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';
import 'package:omega_app/features/home/presentation/widgets/trend_chart.dart';
import 'package:omega_app/features/progress/data/progress_provider.dart';
import 'package:omega_app/features/progress/domain/progress_data.dart';

SessionRow _s(DateTime d, int acc) => SessionRow(
    skill: 'memory', score: acc, accuracy: acc, minutes: 5, playedAt: d);

void main() {
  test('trailingWeeklyAccuracy buckets the last 4 Monday-start weeks', () {
    // Thursday 3 Dec 2026; this week starts Monday 30 Nov.
    final now = DateTime(2026, 12, 3, 12);
    final rows = [
      _s(DateTime(2026, 12, 1), 80), // this week
      _s(DateTime(2026, 12, 2), 60), // this week
      _s(DateTime(2026, 11, 24), 50), // last week
      _s(DateTime(2026, 11, 10), 40), // 3 weeks back
      _s(DateTime(2026, 10, 1), 99), // too old, ignored
    ];
    expect(trailingWeeklyAccuracy(rows, now: now), [40, null, 50, 70]);
    expect(trailingWeeklyAccuracy(const [], now: now), [null, null, null, null]);
  });

  Future<void> pumpCard(WidgetTester tester, List<SessionRow> rows) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        progressSessionsProvider.overrideWith((_) async => rows),
      ],
      child: MaterialApp(
        theme: AppTheme.build(ViewMode.self, const Locale('en')),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WeeklyTrendCard()),
      ),
    ));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('home trend card shows the stub without sessions',
      (tester) async {
    await pumpCard(tester, const []);
    expect(find.text('Weekly trend appears once you have a few sessions.'),
        findsOneWidget);
    expect(find.text('Week 1'), findsNothing);
  });

  testWidgets('home trend card draws four weeks once there are sessions',
      (tester) async {
    await pumpCard(tester, [_s(DateTime.now(), 70)]);
    expect(find.text('Weekly trend appears once you have a few sessions.'),
        findsNothing);
    for (var i = 1; i <= 4; i++) {
      expect(find.text('Week $i'), findsOneWidget);
    }
    // one week of data: a dot only, so the card says why there is no line
    expect(find.text('The trend line appears once two different weeks have sessions.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('two weeks with sessions draw a line without the hint',
      (tester) async {
    final now = DateTime.now();
    await pumpCard(tester, [
      _s(now, 70),
      _s(now.subtract(const Duration(days: 8)), 50),
    ]);
    expect(find.text('The trend line appears once two different weeks have sessions.'),
        findsNothing);
    expect(tester.takeException(), isNull);
  });
}
