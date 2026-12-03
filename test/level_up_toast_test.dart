import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/core/widgets/level_up_toast.dart';

void main() {
  testWidgets('level up toast shows for 2.5 s then goes away', (t) async {
    await t.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (c) => Scaffold(
          body: TextButton(
              onPressed: () => showLevelUpToast(c), child: const Text('go')),
        ),
      ),
    ));
    await t.tap(find.text('go'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('🎉 Level Up!'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 4000));
    expect(find.text('🎉 Level Up!'), findsNothing);
  });
}
