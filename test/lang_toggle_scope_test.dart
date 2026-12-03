import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/widgets/top_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';

Future<void> _pump(WidgetTester t, Widget w) => t.pumpWidget(ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: w),
      ),
    ));

void main() {
  testWidgets('the top bar hides the language switcher by default', (t) async {
    await _pump(t, const OmegaTopBar());
    expect(find.byType(LangToggle), findsNothing);
  });

  testWidgets('login and signup opt in to the switcher', (t) async {
    await _pump(t, const OmegaTopBar(showBack: false, showLang: true));
    expect(find.byType(LangToggle), findsOneWidget);
  });
}
