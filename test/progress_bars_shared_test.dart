import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';
import 'package:omega_app/core/widgets/step_progress.dart';

void main() {
  testWidgets('onboarding step bar draws a visible fill', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(ViewMode.self, const Locale('en')),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: StepProgress(step: 2)),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    final fill = find
        .descendant(
            of: find.byType(FractionallySizedBox),
            matching: find.byType(DecoratedBox))
        .evaluate()
        .map((e) => (e.renderObject! as RenderBox).size)
        .first;
    expect(fill.height, 6);
    expect(fill.width, greaterThan(0));
  });
}
