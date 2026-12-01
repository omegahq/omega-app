import 'package:material_ui/material_ui.dart';

import 'omega_tokens.dart';

/// Builds the Material 3 theme for a view mode and language.
///
/// - ColorScheme is seeded from the brand teal (#0E9487), then pinned to the
///   exact prototype colors where they matter.
/// - Poppins for Latin, Cairo (variable, wght axis) for Arabic.
class AppTheme {
  const AppTheme._();

  static ThemeData build(ViewMode mode, Locale locale) {
    final tokens = OmegaTokens.of(mode);
    final isAr = locale.languageCode == 'ar';

    final scheme = ColorScheme.fromSeed(
      seedColor: OmegaPalette.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: OmegaPalette.primary,
      secondary: OmegaPalette.blue,
      tertiary: OmegaPalette.purple,
      error: OmegaPalette.error,
      surface: OmegaPalette.card,
      onSurface: OmegaPalette.navy,
      outline: OmegaPalette.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: OmegaPalette.bg,
      fontFamily: isAr ? 'Cairo' : 'Poppins',
      extensions: [tokens],
    );

    TextStyle w(TextStyle? s, int weight) => (s ?? const TextStyle()).copyWith(
          color: OmegaPalette.navy,
          fontWeight: FontWeight.values[(weight ~/ 100) - 1],
          fontVariations: isAr ? [FontVariation('wght', weight.toDouble())] : null,
          letterSpacing: isAr ? 0 : null,
        );

    final t = base.textTheme;
    final textTheme = t.copyWith(
      headlineMedium: w(t.headlineMedium, 700).copyWith(fontSize: 24, height: 1.25),
      titleLarge: w(t.titleLarge, 800).copyWith(fontSize: 22, height: 1.2),
      titleMedium: w(t.titleMedium, 700).copyWith(fontSize: 16),
      bodyLarge: w(t.bodyLarge, 500).copyWith(fontSize: 14.5),
      bodyMedium: w(t.bodyMedium, 400).copyWith(fontSize: 14, height: 1.5),
      bodySmall: w(t.bodySmall, 500).copyWith(fontSize: 12, color: OmegaPalette.slate),
      labelLarge: w(t.labelLarge, 600).copyWith(fontSize: 15.5),
      labelMedium: w(t.labelMedium, 600).copyWith(fontSize: 13),
    );

    return base.copyWith(
      textTheme: textTheme,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: OmegaPalette.navy,
        shape: RoundedRectangleBorder(borderRadius: tokens.rMd),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }
}
