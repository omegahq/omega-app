import 'package:material_ui/material_ui.dart';

/// Raw palette lifted from the `:root` block of the HTML prototype.
class OmegaPalette {
  const OmegaPalette._();

  static const primary = Color(0xFF0E9487);
  static const primaryLight = Color(0xFF2EC4B6);
  static const primaryDark = Color(0xFF076B5F);
  static const blue = Color(0xFF3B82F6);
  static const purple = Color(0xFF8B5CF6);
  static const pink = Color(0xFFEC4899);
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFFBBF24);
  static const error = Color(0xFFEF4444);
  static const navy = Color(0xFF0F172A);
  static const slate = Color(0xFF64748B);
  static const bg = Color(0xFFF8FAFC);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFE2E8F0);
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
/// One instance per [ViewMode]; swapping the extension replaces the CSS
/// `body[data-view=...]` overrides.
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

  static final _brand = _g(const [
    OmegaPalette.primary,
    OmegaPalette.primaryLight,
    OmegaPalette.blue,
  ], const [0, 0.45, 1]);

  static final _soft = [
    BoxShadow(
      color: OmegaPalette.navy.withValues(alpha: 0.06),
      blurRadius: 30,
      offset: const Offset(0, 8),
    ),
  ];

  static final _tealText = _g(const [
    OmegaPalette.primary,
    OmegaPalette.blue,
    OmegaPalette.purple,
  ], const [0, 0.55, 1]);

  // Prototype update (home.html --g-child / --g-memory / --g-heart): the
  // purple and pink stops became teal and blue.
  static final _child = _g(const [
    OmegaPalette.blue,
    OmegaPalette.primaryLight,
    OmegaPalette.primary,
  ], const [0, 0.5, 1]);

  static final _memory = _g(const [
    OmegaPalette.primaryLight,
    OmegaPalette.primary,
    OmegaPalette.blue,
  ], const [0, 0.5, 1]);

  static final _heart = _g(const [OmegaPalette.primary, OmegaPalette.blue]);

  /// Token set for a [ViewMode].
  factory OmegaTokens.of(ViewMode mode) {
    switch (mode) {
      case ViewMode.self:
        return OmegaTokens(
          accentGradient: _brand,
          heroGradient: _brand,
          heroShadow: OmegaPalette.primary.withValues(alpha: 0.32),
          textGradient: _tealText,
          accent: OmegaPalette.primary,
          brandGradient: _brand,
          heartGradient: _heart,
          radiusSm: 10,
          radiusMd: 14,
          radiusLg: 18,
          radiusXl: 24,
          softShadow: _soft,
          focusRing: OmegaPalette.primary.withValues(alpha: 0.12),
        );
      case ViewMode.child:
        return OmegaTokens(
          accentGradient: _child,
          heroGradient: _child,
          heroShadow: OmegaPalette.blue.withValues(alpha: 0.35),
          textGradient: _child,
          accent: OmegaPalette.purple,
          brandGradient: _brand,
          heartGradient: _heart,
          radiusSm: 10,
          radiusMd: 14,
          radiusLg: 18,
          radiusXl: 24,
          softShadow: _soft,
          focusRing: OmegaPalette.purple.withValues(alpha: 0.12),
        );
      case ViewMode.memory:
        return OmegaTokens(
          accentGradient: _memory,
          heroGradient: _memory,
          heroShadow: OmegaPalette.primary.withValues(alpha: 0.35),
          textGradient: _memory,
          accent: OmegaPalette.purple,
          brandGradient: _brand,
          heartGradient: _heart,
          radiusSm: 10,
          radiusMd: 14,
          radiusLg: 18,
          radiusXl: 24,
          softShadow: _soft,
          focusRing: OmegaPalette.purple.withValues(alpha: 0.12),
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
