import 'package:material_ui/material_ui.dart';

import 'omega_tokens.dart';

/// Builds the Material 3 theme for a view mode, language and brightness.
///
/// - ColorScheme is seeded from the brand teal, then pinned to the exact
///   palette colours where they matter. The dark scheme is seeded from the
///   dark accent (#34C5B5).
/// - Poppins for Latin, Cairo (variable, wght axis) for Arabic.
/// - Also activates the palette, so widgets that read `OmegaPalette.*` paint
///   with the brightness this theme was built for.
class AppTheme {
  const AppTheme._();

  static ThemeData build(ViewMode mode, Locale locale,
      {Brightness brightness = Brightness.light}) {
    final dark = brightness == Brightness.dark;
    final palette = dark ? OmegaPalette.dark : OmegaPalette.light;
    OmegaPalette.use(palette);

    final tokens = OmegaTokens.of(mode, dark: dark);
    final isAr = locale.languageCode == 'ar';

    final scheme = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: brightness,
    ).copyWith(
      primary: palette.primary,
      secondary: palette.blue,
      tertiary: palette.purple,
      error: palette.error,
      surface: palette.card,
      onSurface: palette.navy,
      onSurfaceVariant: palette.slate,
      outline: palette.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.bg,
      canvasColor: palette.bg,
      dividerColor: palette.border,
      fontFamily: isAr ? 'Cairo' : 'Poppins',
      extensions: [tokens],
    );

    TextStyle w(TextStyle? s, int weight) => (s ?? const TextStyle()).copyWith(
          color: palette.navy,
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
      bodySmall: w(t.bodySmall, 500).copyWith(fontSize: 12, color: palette.slate),
      labelLarge: w(t.labelLarge, 600).copyWith(fontSize: 15.5),
      labelMedium: w(t.labelMedium, 600).copyWith(fontSize: 13),
    );

    return base.copyWith(
      textTheme: textTheme,
      // Dark: Material's default chip fills are tinted greys; use the palette.
      chipTheme: dark
          ? ChipThemeData(
              backgroundColor: palette.card,
              selectedColor: palette.selected,
              disabledColor: palette.track,
              checkmarkColor: palette.primary,
              side: BorderSide(color: palette.border),
              labelStyle: TextStyle(color: palette.navy),
              secondaryLabelStyle: TextStyle(color: palette.navy),
            )
          : null,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        // Light: a dark bar with light text. Dark: a raised surface with the
        // primary text colour, because a light bar would glare.
        backgroundColor: dark ? palette.card : palette.navy,
        contentTextStyle: TextStyle(color: dark ? palette.navy : Colors.white),
        shape: RoundedRectangleBorder(borderRadius: tokens.rMd),
      ),
      // Every text input in the app: a surface box with a visible border that
      // turns teal when focused and red on error.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.card,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: TextStyle(
          color: palette.textMuted,
          fontWeight: FontWeight.w400,
        ),
        border: _inputBorder(tokens, palette.border),
        enabledBorder: _inputBorder(tokens, palette.border),
        disabledBorder: _inputBorder(tokens, palette.border),
        focusedBorder: _inputBorder(tokens, palette.primary, 2),
        errorBorder: _inputBorder(tokens, palette.error),
        focusedErrorBorder: _inputBorder(tokens, palette.error, 2),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  static OutlineInputBorder _inputBorder(OmegaTokens t, Color c, [double w = 1.5]) =>
      OutlineInputBorder(
        borderRadius: t.rMd,
        borderSide: BorderSide(color: c, width: w),
      );
}
