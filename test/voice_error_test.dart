import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/l10n/gen/app_localizations.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';
import 'package:omega_app/features/memory_bank/data/memory_bank_controller.dart';
import 'package:omega_app/features/memory_bank/domain/memory_bank.dart';
import 'package:omega_app/features/voice_agent/data/gemini_live.dart';
import 'package:omega_app/features/voice_agent/data/voice_token_service.dart';
import 'package:omega_app/features/voice_agent/presentation/memory_play_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Token extends VoiceTokenService {
  _Token(super.ref);
  @override
  Future<String> fetchEphemeralToken({String mode = 'adult'}) async => 'token';
}

/// The raw message the voice service really produced (the Gemini free tier
/// notice). None of it may reach the screen.
const _raw = 'The voice service closed the connection '
    '(code 1008: The Gemini API free tier is not available for this project)';

Future<GeminiLiveSession> _fail(
        {required String token,
        required String systemInstruction,
        String? voiceName}) async =>
    throw StateError(_raw);

void main() {
  testWidgets('a voice failure shows the plain message, not the raw error',
      (tester) async {
    tester.view.physicalSize = const Size(430, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'omega_lang': 'en'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        voiceTokenServiceProvider.overrideWith((ref) => _Token(ref)),
        geminiConnectorProvider.overrideWith((ref) => _fail),
        memoryItemsProvider.overrideWith((ref) async => const [
              MemoryItem(id: 'm1', category: 'person', title: 'Mom'),
            ]),
      ],
      child: MaterialApp(
        theme: AppTheme.build(ViewMode.self, const Locale('en')),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // Watched here first, so the bank has resolved by the time the
        // screen reads it on tap.
        home: Consumer(builder: (context, ref, _) {
          ref.watch(memoryItemsProvider);
          return const MemoryPlayScreen();
        }),
      ),
    ));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Tap to speak'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
    expect(find.textContaining('code 1008'), findsNothing);
    expect(find.textContaining('Bad state'), findsNothing);
  });
}
