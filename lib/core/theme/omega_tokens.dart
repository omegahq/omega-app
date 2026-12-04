import 'package:material_ui/material_ui.dart';

/// One palette per brightness.
///
/// The light instance is the `:root` block of the HTML prototype. The dark one
/// is the dark design: deep teal backgrounds, raised surfaces, one accent, and
/// the gradients for identity cards and progress fills.
///
/// Widgets read the active palette through the [OmegaPalette] statics, whose
/// names are the prototype's ([navy] is the primary text colour, [slate] the
/// secondary one), so they follow the brightness without being touched.
/// [OmegaPalette.use] swaps the active instance; the app does that once per
/// build from `AppTheme.build`, so a widget built in the same frame always
/// paints with the palette its theme was built from.
@immutable
class OmegaColors {
  const OmegaColors({
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.blue,
    required this.purple,
    required this.pink,
    required this.success,
    required this.warning,
    required this.error,
    required this.navy,
    required this.slate,
    required this.textMuted,
    required this.bg,
    required this.card,
    required this.border,
    required this.navBar,
    required this.navBorder,
    required this.inactiveDots,
    required this.selected,
    required this.glass,
    required this.onAccent,
    required this.onCardButton,
    required this.onCardButtonText,
    required this.track,
    required this.backgroundGradient,
    required this.heroGradient,
    required this.avatarGradient,
    required this.progressGradient,
  });

  /// Brand accent. Dark uses the lighter teal so it reads on a dark surface.
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color blue;
  final Color purple;
  final Color pink;
  final Color success;
  final Color warning;
  final Color error;

  /// Primary text (the prototype's `--navy`).
  final Color navy;

  /// Secondary text (the prototype's `--slate`).
  final Color slate;

  /// Nav labels and other low-emphasis text.
  final Color textMuted;

  /// Page background. In dark this is the deepest stop of
  /// [backgroundGradient], so a screen that paints [bg] flat still matches it.
  final Color bg;

  /// Cards, sheets, inputs, anything raised off [bg].
  final Color card;
  final Color border;

  /// Bottom navigation bar.
  final Color navBar;
  final Color navBorder;
  final Color inactiveDots;

  /// Selected pill / segmented background.
  final Color selected;

  /// Translucent circular buttons on the page background.
  final Color glass;

  /// Text and icons that sit on an accent or hero gradient.
  final Color onAccent;

  /// Button on a hero card: background and label.
  final Color onCardButton;
  final Color onCardButtonText;

  /// Progress bar track.
  final Color track;

  /// The page background gradient. Null in light, where [bg] is flat.
  final LinearGradient? backgroundGradient;

  /// Identity gradients (hero card, avatar, progress fill).
  final LinearGradient heroGradient;
  final LinearGradient avatarGradient;
  final LinearGradient progressGradient;
}

/// The active palette, and the light/dark pair to choose from.
class OmegaPalette {
  const OmegaPalette._();

  static const light = OmegaColors(
    primary: Color(0xFF0E9487),
    primaryLight: Color(0xFF2EC4B6),
    primaryDark: Color(0xFF076B5F),
    blue: Color(0xFF3B82F6),
    purple: Color(0xFF8B5CF6),
    pink: Color(0xFFEC4899),
    success: Color(0xFF22C55E),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFEF4444),
    navy: Color(0xFF0F172A),
    slate: Color(0xFF64748B),
    textMuted: Color(0xFF94A3B8),
    bg: Color(0xFFF8FAFC),
    card: Color(0xFFFFFFFF),
    border: Color(0xFFE2E8F0),
    navBar: Color(0xFFFFFFFF),
    navBorder: Color(0xFFE2E8F0),
    inactiveDots: Color(0xFFCBD5E1),
    selected: Color(0xFFE6F7F5),
    glass: Color(0xFFFFFFFF),
    onAccent: Color(0xFFFFFFFF),
    onCardButton: Color(0xFFFFFFFF),
    onCardButtonText: Color(0xFF0E9487),
    track: Color(0xFFE2E8F0),
    backgroundGradient: null,
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0E9487), Color(0xFF2EC4B6), Color(0xFF3B82F6)],
      stops: [0, 0.45, 1],
    ),
    avatarGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0E9487), Color(0xFF2EC4B6), Color(0xFF3B82F6)],
      stops: [0, 0.45, 1],
    ),
    progressGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0E9487), Color(0xFF3B82F6)],
    ),
  );

  static const dark = OmegaColors(
    primary: Color(0xFF34C5B5),
    primaryLight: Color(0xFF5ED6C8),
    primaryDark: Color(0xFF0A5F56),
    blue: Color(0xFF3E7FD6),
    purple: Color(0xFF8B5CF6),
    pink: Color(0xFFEC4899),
    success: Color(0xFF22C55E),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFEF4444),
    navy: Color(0xFFE8F0F1),
    slate: Color(0xFFA4B8BD),
    textMuted: Color(0xFF8CA1A7),
    bg: Color(0xFF0B1418),
    card: Color(0xFF15262B),
    border: Color(0xFF223A40),
    navBar: Color(0xFF101F24),
    navBorder: Color(0xFF1E343A),
    inactiveDots: Color(0xFF2C444B),
    selected: Color(0xFF12353A),
    glass: Color(0xFF15262B),
    onAccent: Color(0xFFE8F0F1),
    onCardButton: Color(0xFFE6F2F0),
    onCardButtonText: Color(0xFF0A5F56),
    track: Color(0xFF1E343A),
    backgroundGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF10201F), Color(0xFF0C171B), Color(0xFF0B1418)],
      stops: [0, 0.55, 1],
    ),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0A6359), Color(0xFF167A73), Color(0xFF285A9E)],
    ),
    avatarGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0F8F82), Color(0xFF2F6DBF)],
    ),
    progressGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1FA597), Color(0xFF3E7FD6)],
    ),
  );

  static OmegaColors _active = light;

  /// The palette widgets read. Set by `AppTheme.build`.
  static OmegaColors get active => _active;

  static void use(OmegaColors palette) => _active = palette;
  static bool get isDark => identical(_active, dark);

  /// A dark page color that is dark in both modes (navy in light, the dark
  /// page color in dark). `navy` is the text color, so it flips to near white
  /// in dark and cannot be used as a dark background.
  static Color get deepSurface => isDark ? dark.bg : light.navy;

  static Color get primary => _active.primary;
  static Color get primaryLight => _active.primaryLight;
  static Color get primaryDark => _active.primaryDark;
  static Color get blue => _active.blue;
  static Color get purple => _active.purple;
  static Color get pink => _active.pink;
  static Color get success => _active.success;
  static Color get warning => _active.warning;
  static Color get error => _active.error;
  static Color get navy => _active.navy;
  static Color get slate => _active.slate;
  static Color get textMuted => _active.textMuted;
  static Color get bg => _active.bg;
  static Color get card => _active.card;
  static Color get border => _active.border;
  static Color get navBar => _active.navBar;
  static Color get navBorder => _active.navBorder;
  static Color get inactiveDots => _active.inactiveDots;
  static Color get selected => _active.selected;
  static Color get glass => _active.glass;
  static Color get onAccent => _active.onAccent;
  static Color get onCardButton => _active.onCardButton;
  static Color get onCardButtonText => _active.onCardButtonText;
  static Color get track => _active.track;
  static LinearGradient? get backgroundGradient => _active.backgroundGradient;
  static LinearGradient get heroGradient => _active.heroGradient;
  static LinearGradient get avatarGradient => _active.avatarGradient;
  static LinearGradient get progressGradient => _active.progressGradient;
}

/// The three experiences of the prototype (`body[data-view]`).
enum ViewMode { self, child, memory }

LinearGradient _g(List<Color> colors, [List<double>? stops]) => LinearGradient(
      // CSS 135deg == top-left to bottom-right.
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: colors,
      stops: stops,
    );

/// Design tokens Material 3 has no slot for: gradients, radii, shadows.
/// One instance per [ViewMode] and brightness; swapping the extension replaces
/// the CSS `body[data-view=...]` overrides.
@immutable
class OmegaTokens extends ThemeExtension<OmegaTokens> {
  const OmegaTokens({
    required this.accentGradient,
    required this.heroGradient,
    required this.heroShadow,
    required this.textGradient,
    required this.accent,
    required this.brandGradient,
    required this.heartGradient,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusXl,
    required this.softShadow,
    required this.focusRing,
  });

  /// Gradient used for avatar, section markers, progress bars of this mode.
  final LinearGradient accentGradient;
  final LinearGradient heroGradient;
  final Color heroShadow;
  final LinearGradient textGradient;
  final Color accent;

  /// Always the teal brand gradient (buttons on auth screens).
  final LinearGradient brandGradient;
  final LinearGradient heartGradient;

  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusXl;
  static const double radiusPill = 999;

  final List<BoxShadow> softShadow;
  final Color focusRing;

  BorderRadius get rSm => BorderRadius.circular(radiusSm);
  BorderRadius get rMd => BorderRadius.circular(radiusMd);
  BorderRadius get rLg => BorderRadius.circular(radiusLg);
  BorderRadius get rXl => BorderRadius.circular(radiusXl);

  List<BoxShadow> get heroShadows => [
        BoxShadow(
          color: heroShadow,
          blurRadius: 40,
          offset: const Offset(0, 20),
        ),
      ];

  /// Token set for a [ViewMode] and brightness. Dark keeps the prototype's
  /// per-mode accent but uses the dark identity gradients and a black shadow.
  factory OmegaTokens.of(ViewMode mode, {bool dark = false}) {
    final p = dark ? OmegaPalette.dark : OmegaPalette.light;
    final brand = dark
        ? _g(const [Color(0xFF168F83), Color(0xFF1FA597), Color(0xFF3569B0)],
            const [0, 0.45, 1])
        : _g(const [Color(0xFF0E9487), Color(0xFF2EC4B6), Color(0xFF3B82F6)],
            const [0, 0.45, 1]);
    final tealText = dark
        ? _g(const [Color(0xFF5ED6C8), Color(0xFF3E7FD6), Color(0xFF8B5CF6)],
            const [0, 0.55, 1])
        : _g(const [Color(0xFF0E9487), Color(0xFF3B82F6), Color(0xFF8B5CF6)],
            const [0, 0.55, 1]);
    final childGradient = dark
        ? _g(const [Color(0xFF3569B0), Color(0xFF1FA597), Color(0xFF168F83)],
            const [0, 0.5, 1])
        : _g(const [Color(0xFF3B82F6), Color(0xFF2EC4B6), Color(0xFF0E9487)],
            const [0, 0.5, 1]);
    final memoryGradient = dark
        ? _g(const [Color(0xFF1FA597), Color(0xFF168F83), Color(0xFF3569B0)],
            const [0, 0.5, 1])
        : _g(const [Color(0xFF2EC4B6), Color(0xFF0E9487), Color(0xFF3B82F6)],
            const [0, 0.5, 1]);
    final heart = dark
        ? _g(const [Color(0xFF1FA597), Color(0xFF3569B0)])
        : _g(const [Color(0xFF0E9487), Color(0xFF3B82F6)]);
    final soft = [
      BoxShadow(
        color: dark
            ? Colors.black.withValues(alpha: 0.45)
            : p.navy.withValues(alpha: 0.06),
        blurRadius: dark ? 24 : 30,
        offset: const Offset(0, 8),
      ),
    ];

    switch (mode) {
      case ViewMode.self:
        return OmegaTokens(
          accentGradient: brand,
          heroGradient: p.heroGradient,
          heroShadow: p.primary.withValues(alpha: dark ? 0.2 : 0.32),
          textGradient: tealText,
          accent: p.primary,
          brandGradient: brand,
          heartGradient: heart,
          radiusSm: 10,
          radiusMd: 14,
          radiusLg: 18,
          radiusXl: 24,
          softShadow: soft,
          focusRing: p.primary.withValues(alpha: dark ? 0.3 : 0.12),
        );
      case ViewMode.child:
        return OmegaTokens(
          accentGradient: childGradient,
          heroGradient: p.heroGradient,
          heroShadow: p.blue.withValues(alpha: dark ? 0.22 : 0.35),
          textGradient: childGradient,
          accent: dark ? p.blue : p.purple,
          brandGradient: brand,
          heartGradient: heart,
          radiusSm: 10,
          radiusMd: 14,
          radiusLg: 18,
          radiusXl: 24,
          softShadow: soft,
          focusRing: p.blue.withValues(alpha: dark ? 0.3 : 0.12),
        );
      case ViewMode.memory:
        return OmegaTokens(
          accentGradient: memoryGradient,
          heroGradient: p.heroGradient,
          heroShadow: p.primary.withValues(alpha: dark ? 0.22 : 0.35),
          textGradient: memoryGradient,
          accent: dark ? p.primaryLight : p.purple,
          brandGradient: brand,
          heartGradient: heart,
          radiusSm: 10,
          radiusMd: 14,
          radiusLg: 18,
          radiusXl: 24,
          softShadow: soft,
          focusRing: p.purple.withValues(alpha: dark ? 0.3 : 0.12),
        );
    }
  }

  @override
  OmegaTokens copyWith({
    LinearGradient? accentGradient,
    LinearGradient? heroGradient,
    Color? heroShadow,
    LinearGradient? textGradient,
    Color? accent,
  }) =>
      OmegaTokens(
        accentGradient: accentGradient ?? this.accentGradient,
        heroGradient: heroGradient ?? this.heroGradient,
        heroShadow: heroShadow ?? this.heroShadow,
        textGradient: textGradient ?? this.textGradient,
        accent: accent ?? this.accent,
        brandGradient: brandGradient,
        heartGradient: heartGradient,
        radiusSm: radiusSm,
        radiusMd: radiusMd,
        radiusLg: radiusLg,
        radiusXl: radiusXl,
        softShadow: softShadow,
        focusRing: focusRing,
      );

  @override
  OmegaTokens lerp(ThemeExtension<OmegaTokens>? other, double t) {
    if (other is! OmegaTokens) return this;
    return t < 0.5 ? this : other;
  }
}

extension OmegaTheme on BuildContext {
  OmegaTokens get tokens => Theme.of(this).extension<OmegaTokens>()!;
}
