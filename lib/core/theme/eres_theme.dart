import 'package:flutter/material.dart';

/// ERES design tokens. The palette follows the approved Solar Amber direction.
abstract final class EresColors {
  static const deep = Color(0xFF17130D);
  static const surface = Color(0xFF332719);
  static const amber = Color(0xFFC58A36);
  static const glow = Color(0xFFF0C77D);
  static const cream = Color(0xFFFFF7E8);
  static const lightCanvas = Color(0xFFFFF9EF);
  static const lightSurface = Color(0xFFFFFFFF);
  static const darkText = Color(0xFF211A12);
  static const muted = Color(0xFF9B8A73);
  static const outline = Color(0xFF665039);
}

abstract final class EresTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: EresColors.amber,
      brightness: brightness,
      primary: EresColors.amber,
      secondary: EresColors.glow,
      surface: dark ? EresColors.deep : EresColors.lightSurface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? EresColors.deep : EresColors.lightCanvas,
      fontFamily: 'Roboto',
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? EresColors.deep : EresColors.lightCanvas,
        foregroundColor: dark ? EresColors.cream : EresColors.darkText,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? const Color(0xFF211A12) : Colors.white,
        indicatorColor: EresColors.amber.withValues(alpha: .18),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: dark ? EresColors.cream : EresColors.darkText,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: dark ? EresColors.surface : EresColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: dark ? EresColors.outline.withValues(alpha: .42) : EresColors.amber.withValues(alpha: .16),
          ),
        ),
      ),
    );
  }
}
