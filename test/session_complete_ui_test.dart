import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';
import 'package:omega_app/features/exercise/presentation/session_complete_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('session complete: stats, compare cards, rows, no replay',
      (tester) async {
    tester.view.physicalSize = const Size(750, 1400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final n = DateTime.now();
    final today = '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
    SharedPreferences.setMockInitialValues({
      'omega_workout_date': today,
      'omega_workout_queue':
          '[{"key":"memory","minutes":8,"rank":1,"done":true},'
              '{"key":"attention","minutes":6,"rank":2,"done":true}]',
      'omega_memory_result': '{"accuracy":80}',
      'omega_attention_result': '{"accuracy":45}',
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        theme: AppTheme.build(ViewMode.self, const Locale('en')),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SessionCompleteScreen(),
      ),
    ));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('scHeroIcon')), findsOneWidget);
    // upper-case stat labels, as in the prototype
    expect(find.text('TOTAL SCORE'), findsOneWidget);
    expect(find.text('EXERCISES'), findsOneWidget);
    // two exercise rows with accuracy chips
    expect(find.text('80%'), findsWidgets);
    expect(find.text('45%'), findsWidgets);
    // compare bars have filled after their delay
    final w = tester.getSize(find.byKey(const Key('fillAfter')).first).width;
    expect(w, greaterThan(0));
    final inner = tester.getSize(find
        .descendant(
            of: find.byKey(const Key('fillAfter')).first,
            matching: find.byType(FractionallySizedBox))
        .first);
    expect(inner.width, greaterThan(0));
    // the rows are in a plain column: scrolling away and back keeps them
    // fully visible instead of fading in again
    final scroll = find.byType(SingleChildScrollView);
    await tester.drag(scroll, const Offset(0, -3000));
    await tester.pump();
    await tester.drag(scroll, const Offset(0, 3000));
    await tester.pump();
    final op = tester.widget<Opacity>(find
        .ancestor(of: find.text('45%').last, matching: find.byType(Opacity))
        .first);
    expect(op.opacity, 1.0);
  });
}
