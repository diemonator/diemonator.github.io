import 'package:material_ui/material_ui.dart';

/// "Aurora": a deep-navy (or cool paper) ground lit by a blue → cyan → emerald
/// gradient. The gradient is the brand; flat colours stay quiet around it.
///
/// Both schemes are written out rather than seeded, so neutrals keep their
/// slight cool tint and contrast stays predictable.
sealed class AppColors {
  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF2563EB),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDCE7FE),
    onPrimaryContainer: Color(0xFF0B2A6B),
    secondary: Color(0xFF047857),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFD1FAE5),
    onSecondaryContainer: Color(0xFF053527),
    tertiary: Color(0xFF0E7490),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFCFF3FA),
    onTertiaryContainer: Color(0xFF06333F),
    error: Color(0xFFB91C1C),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFF5F7FA),
    onSurface: Color(0xFF0F172A),
    onSurfaceVariant: Color(0xFF526077),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFBFCFE),
    surfaceContainer: Color(0xFFEEF2F7),
    surfaceContainerHigh: Color(0xFFE4EAF2),
    surfaceContainerHighest: Color(0xFFD9E1EC),
    outline: Color(0xFFC8D2E0),
    outlineVariant: Color(0xFFDFE5EE),
    inverseSurface: Color(0xFF0F172A),
    onInverseSurface: Color(0xFFF1F5F9),
    inversePrimary: Color(0xFF60A5FA),
    shadow: Color(0xFF0B1B3A),
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF60A5FA),
    onPrimary: Color(0xFF082247),
    primaryContainer: Color(0xFF10305E),
    onPrimaryContainer: Color(0xFFDBEAFE),
    secondary: Color(0xFF34D399),
    onSecondary: Color(0xFF03291D),
    secondaryContainer: Color(0xFF0A3D2C),
    onSecondaryContainer: Color(0xFFD1FAE5),
    tertiary: Color(0xFF22D3EE),
    onTertiary: Color(0xFF042F38),
    tertiaryContainer: Color(0xFF0B3A45),
    onTertiaryContainer: Color(0xFFCFF7FD),
    error: Color(0xFFF87171),
    onError: Color(0xFF450A0A),
    surface: Color(0xFF070B14),
    onSurface: Color(0xFFE6EDF7),
    onSurfaceVariant: Color(0xFF93A1B8),
    surfaceContainerLowest: Color(0xFF04070D),
    surfaceContainerLow: Color(0xFF0E1524),
    surfaceContainer: Color(0xFF131B2D),
    surfaceContainerHigh: Color(0xFF1A2338),
    surfaceContainerHighest: Color(0xFF222C44),
    outline: Color(0xFF2C3852),
    outlineVariant: Color(0xFF1B2437),
    inverseSurface: Color(0xFFE6EDF7),
    onInverseSurface: Color(0xFF0F172A),
    inversePrimary: Color(0xFF2563EB),
    shadow: Color(0xFF000000),
  );

  /// The brand gradient stops: blue → cyan → emerald.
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
