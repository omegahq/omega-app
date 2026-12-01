import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';
import 'package:omega_app/features/home/presentation/widgets/home_cards.dart';

void main() {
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
  });
}
