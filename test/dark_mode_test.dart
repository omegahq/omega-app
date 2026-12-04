import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omega_app/app.dart';
import 'package:omega_app/core/router/app_router.dart';
import 'package:omega_app/core/state/prefs.dart';
import 'package:omega_app/core/theme/app_theme.dart';
import 'package:omega_app/core/theme/omega_tokens.dart';
import 'package:omega_app/features/assessment/presentation/widgets/game_bits.dart';
import 'package:omega_app/features/ai_analysis/data/sleep_stress_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _boot(WidgetTester tester, String theme,
    {String route = '/settings'}) async {
  tester.view.physicalSize = const Size(1100, 2200);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final today = SleepStressPromptGate.stamp(DateTime.now());
  SharedPreferences.setMockInitialValues({
    'omega_lang': 'en',
    'omega_local_signed_in': true,
    'omega_theme_mode': theme,
    'sleep_stress_prompt_date': today,
    'omega_daily_checkin_date_me': today,
    'omega_profile_v1': jsonEncode({
      'account_type': 'myself',
      'user_name': 'Laila',
      'age': 40,
      'onboarding_complete': true,
      'days': ['mon', 'wed'],
      'daily_minutes': 15,
    }),
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const OmegaApp(),
  ));
  await tester.pumpAndSettle();
  final c = ProviderScope.containerOf(tester.element(find.byType(OmegaApp)));
  c.read(routerProvider).go(route);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 400));
  return c;
}

void main() {
  test('dark palette matches the specified hex values', () {
    const d = OmegaPalette.dark;
    expect(d.card, const Color(0xFF15262B));
    expect(d.border, const Color(0xFF223A40));
    expect(d.navBar, const Color(0xFF101F24));
    expect(d.navBorder, const Color(0xFF1E343A));
    expect(d.track, const Color(0xFF1E343A));
    expect(d.inactiveDots, const Color(0xFF2C444B));
    expect(d.navy, const Color(0xFFE8F0F1));
    expect(d.slate, const Color(0xFFA4B8BD));
    expect(d.textMuted, const Color(0xFF8CA1A7));
    expect(d.primary, const Color(0xFF34C5B5));
    expect(d.primaryLight, const Color(0xFF5ED6C8));
    expect(d.selected, const Color(0xFF12353A));
    expect(d.onCardButton, const Color(0xFFE6F2F0));
    expect(d.onCardButtonText, const Color(0xFF0A5F56));
    expect(d.backgroundGradient!.colors,
        const [Color(0xFF10201F), Color(0xFF0C171B), Color(0xFF0B1418)]);
    expect(d.heroGradient.colors,
        const [Color(0xFF0A6359), Color(0xFF167A73), Color(0xFF285A9E)]);
    expect(
        d.avatarGradient.colors, const [Color(0xFF0F8F82), Color(0xFF2F6DBF)]);
    expect(d.progressGradient.colors,
        const [Color(0xFF1FA597), Color(0xFF3E7FD6)]);
  });

  testWidgets('AppTheme.build with dark brightness gives a dark theme',
      (tester) async {
    final theme = AppTheme.build(ViewMode.self, const Locale('en'),
        brightness: Brightness.dark);
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, const Color(0xFF0B1418));
    AppTheme.build(ViewMode.self, const Locale('en'));
    expect(OmegaPalette.bg, const Color(0xFFF8FAFC));
  });

  testWidgets('the settings theme pills persist omega_theme_mode',
      (tester) async {
    await _boot(tester, 'light');
    expect(OmegaPalette.isDark, isFalse);
    await tester.tap(find.text('Dark'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('omega_theme_mode'), 'dark');
    expect(OmegaPalette.isDark, isTrue);
    await tester.tap(find.text('Auto'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(prefs.getString('omega_theme_mode'), 'system');
  });

  testWidgets('a saved dark choice boots dark', (tester) async {
    await _boot(tester, 'dark');
    expect(OmegaPalette.isDark, isTrue);
  });

  testWidgets('a saved light choice boots light', (tester) async {
    await _boot(tester, 'light');
    expect(OmegaPalette.isDark, isFalse);
  });

  testWidgets('Voice Mode sits directly under Sound Effects', (tester) async {
    await _boot(tester, 'light');
    final sound = tester.getTopLeft(find.text('Sound effects')).dy;
    final voice = tester.getTopLeft(find.text('Voice Mode')).dy;
    final others = ['App Language', 'Font Size', 'Theme', 'Notifications']
        .where((t) => find.text(t).evaluate().isNotEmpty)
        .map((t) => tester.getTopLeft(find.text(t)).dy);
    expect(voice, greaterThan(sound));
    for (final y in others) {
      expect(y < sound || y > voice, isTrue);
    }
  });

  testWidgets('dark theme chips use palette colors', (tester) async {
    final theme = AppTheme.build(ViewMode.self, const Locale('en'),
        brightness: Brightness.dark);
    expect(theme.chipTheme.backgroundColor, const Color(0xFF15262B));
    expect(theme.chipTheme.selectedColor, const Color(0xFF12353A));
    AppTheme.build(ViewMode.self, const Locale('en'));
  });

  test('deepSurface is dark in both modes (navy flips to light in dark)', () {
    OmegaPalette.use(OmegaPalette.light);
    expect(OmegaPalette.deepSurface, const Color(0xFF0F172A));
    OmegaPalette.use(OmegaPalette.dark);
    expect(OmegaPalette.deepSurface, const Color(0xFF0B1418));
    expect(OmegaPalette.navy.computeLuminance(), greaterThan(0.5));
    OmegaPalette.use(OmegaPalette.light);
  });

  test('answer feedback fills are dark in dark and pastel in light', () {
    OmegaPalette.use(OmegaPalette.light);
    expect(correctFill, const Color(0xFFDCFCE7));
    expect(wrongFill, const Color(0xFFFEE2E2));
    OmegaPalette.use(OmegaPalette.dark);
    for (final c in [correctFill, wrongFill, selectedFill]) {
      expect(c.computeLuminance(), lessThan(0.05));
      // Light answer text keeps a readable contrast on it.
      expect(
          (OmegaPalette.navy.computeLuminance() + 0.05) /
              (c.computeLuminance() + 0.05),
          greaterThan(7));
    }
    OmegaPalette.use(OmegaPalette.light);
  });
}
