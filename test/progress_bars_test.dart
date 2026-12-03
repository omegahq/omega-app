import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';
import 'package:omega_app/features/home/domain/session_plan.dart';
import 'package:omega_app/features/home/presentation/widgets/home_cards.dart';

void main() {
  test('level cut-offs match the prototype (85, 70, 50, 30)', () {
    expect([for (final a in [0, 29, 30, 49, 50, 69, 70, 84, 85, 100]) levelFromAccuracy(a)],
        [1, 1, 2, 2, 3, 3, 4, 4, 5, 5]);
  });

  testWidgets('home skill bars draw a visible fill', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(ViewMode.self, const Locale('en')),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(
          body: SkillBars(scores: {'memory': 80, 'attention': 40})),
    ));
    await tester.pump(const Duration(seconds: 2));
    final fills = find
        .descendant(
            of: find.byType(FractionallySizedBox),
            matching: find.byType(DecoratedBox))
        .evaluate()
        .map((e) => (e.renderObject! as RenderBox).size)
        .toList();
    expect(fills.length, 5);
    // memory 80%, attention 40% of the track, full 6 px height
    expect(fills[0].height, 6);
    expect(fills[1].height, 6);
    expect(fills[0].width, greaterThan(fills[1].width * 1.9));
    // skills without a score stay empty
    expect(fills[2].width, 0);
    // coloured percent and level badge per scored skill
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(2));
    final pct = tester.widget<Text>(find.text('80%'));
    expect(pct.style!.color, OmegaPalette.success);
    expect(tester.widget<Text>(find.text('40%')).style!.color, OmegaPalette.warning);
  });
}
