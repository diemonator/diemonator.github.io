import 'package:material_ui/material_ui.dart';

/// "Aurora": an ink-dark (or paper-light) ground lit by a violet → pink → cyan
/// gradient. The gradient is the brand; flat colours stay quiet around it.
///
/// Both schemes are written out rather than seeded, so neutrals keep their
/// slight cool tint and contrast stays predictable.
sealed class AppColors {
  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF6D28D9),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFEDE7FF),
    onPrimaryContainer: Color(0xFF2A1065),
    secondary: Color(0xFF0E7490),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFD5F5FB),
    onSecondaryContainer: Color(0xFF07343F),
    tertiary: Color(0xFFDB2777),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFCE4F0),
    onTertiaryContainer: Color(0xFF4A0B28),
    error: Color(0xFFB91C1C),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFF6F6FB),
    onSurface: Color(0xFF14141F),
    onSurfaceVariant: Color(0xFF5A5A70),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFBFBFE),
    surfaceContainer: Color(0xFFEFEFF7),
    surfaceContainerHigh: Color(0xFFE6E6F1),
    surfaceContainerHighest: Color(0xFFDCDCEA),
    outline: Color(0xFFCBCBDD),
    outlineVariant: Color(0xFFE1E1EC),
    inverseSurface: Color(0xFF14141F),
    onInverseSurface: Color(0xFFF3F3F9),
    inversePrimary: Color(0xFFA78BFA),
    shadow: Color(0xFF1B1035),
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFA78BFA),
    onPrimary: Color(0xFF1E1235),
    primaryContainer: Color(0xFF2A1F4D),
    onPrimaryContainer: Color(0xFFE4DCFF),
    secondary: Color(0xFF22D3EE),
    onSecondary: Color(0xFF042F38),
    secondaryContainer: Color(0xFF0B3A45),
    onSecondaryContainer: Color(0xFFCFF7FD),
    tertiary: Color(0xFFF472B6),
    onTertiary: Color(0xFF45081F),
    tertiaryContainer: Color(0xFF4C1430),
    onTertiaryContainer: Color(0xFFFFD9EA),
    error: Color(0xFFF87171),
    onError: Color(0xFF450A0A),
    surface: Color(0xFF0A0A12),
    onSurface: Color(0xFFECECF4),
    onSurfaceVariant: Color(0xFF9D9DB4),
    surfaceContainerLowest: Color(0xFF06060C),
    surfaceContainerLow: Color(0xFF12121D),
    surfaceContainer: Color(0xFF181825),
    surfaceContainerHigh: Color(0xFF1F1F2E),
    surfaceContainerHighest: Color(0xFF282839),
    outline: Color(0xFF34344A),
    outlineVariant: Color(0xFF222232),
    inverseSurface: Color(0xFFECECF4),
    onInverseSurface: Color(0xFF14141F),
    inversePrimary: Color(0xFF6D28D9),
    shadow: Color(0xFF000000),
  );

  /// The brand gradient stops: violet → pink → cyan.
  static List<Color> brand(ColorScheme colors) => [
    colors.primary,
    colors.tertiary,
    colors.secondary,
  ];

  static LinearGradient brandGradient(
    ColorScheme colors, {
    Alignment begin = Alignment.topLeft,
    Alignment end = Alignment.bottomRight,
  }) {
    return LinearGradient(begin: begin, end: end, colors: brand(colors));
  }

  /// Translucent panel fill that lets the aurora glow through. Alpha on the
  /// colour, not an Opacity widget, so it never costs a saveLayer.
  static Color glass(ColorScheme colors) {
    return colors.surfaceContainerLow.withValues(
      alpha: colors.brightness == Brightness.dark ? 0.72 : 0.78,
    );
  }
}
