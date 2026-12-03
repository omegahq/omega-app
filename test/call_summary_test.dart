import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';
import 'package:omega_app/features/voice_agent/domain/session_games.dart';
import 'package:omega_app/features/voice_agent/presentation/call_summary.dart';

Widget _host(Widget child) => MaterialApp(
      theme: AppTheme.build(ViewMode.self, const Locale('en')),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('kid summary shows games, correct, stars and level',
      (tester) async {
    final p = GameProgress()
      ..record(true, true, Persona.kid)
      ..record(false, false, Persona.kid);
    await tester.pumpWidget(_host(CallSummary(
        kid: true,
        time: const Duration(seconds: 125),
        viewed: 3,
        progress: p,
        onHome: () {})));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('You are a hero!'), findsOneWidget);
    expect(find.text('2:05'), findsOneWidget);
    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('Level'), findsOneWidget);
    expect(find.text('Memories seen'), findsNothing);
  });

  testWidgets('adult summary shows memories seen and the stars message',
      (tester) async {
    final p = GameProgress()..record(true, true, Persona.adult);
    await tester.pumpWidget(_host(CallSummary(
        kid: false,
        time: const Duration(seconds: 61),
        viewed: 4,
        progress: p,
        onHome: () {})));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Well done!'), findsOneWidget);
    expect(find.text('Memories seen'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Correct'), findsNothing);
    expect(
        find.text(
            'Your memory worked nicely today and you earned 1 stars. Proud of you. See you next time.'),
        findsOneWidget);
  });

  testWidgets('adult with no stars gets the plain message', (tester) async {
    await tester.pumpWidget(_host(CallSummary(
        kid: false,
        time: Duration.zero,
        viewed: 0,
        progress: GameProgress(),
        onHome: () {})));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Your memory worked nicely today. See you soon.'),
        findsOneWidget);
  });
}
