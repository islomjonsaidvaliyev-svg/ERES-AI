import 'package:flutter/material.dart';

abstract final class EresPalette {
  static const ink = Color(0xFF0B1018);
  static const darkSurface = Color(0xFF182433);
  static const darkRaised = Color(0xFF213247);
  static const ice = Color(0xFF8BD8FF);
  static const iceText = Color(0xFFD9F2FF);
  static const mutedDark = Color(0xFF8FA9BC);
  static const outlineDark = Color(0xFF42627B);

  static const canvas = Color(0xFFF2F8FC);
  static const white = Color(0xFFFFFFFF);
  static const lightRaised = Color(0xFFE8F3FA);
  static const navy = Color(0xFF102131);
  static const mutedLight = Color(0xFF526B7A);
  static const blue = Color(0xFF246B91);
  static const outlineLight = Color(0xFF668397);
}

abstract final class EresTheme {
  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: isDark ? EresPalette.ice : EresPalette.blue,
      brightness: brightness,
    ).copyWith(
      primary: isDark ? EresPalette.ice : EresPalette.blue,
      onPrimary: isDark ? EresPalette.ink : EresPalette.white,
      surface: isDark ? EresPalette.darkSurface : EresPalette.white,
      onSurface: isDark ? EresPalette.iceText : EresPalette.navy,
      outline: isDark ? EresPalette.outlineDark : EresPalette.outlineLight,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          isDark ? EresPalette.ink : EresPalette.canvas,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? EresPalette.ink : EresPalette.canvas,
        foregroundColor: isDark ? EresPalette.iceText : EresPalette.navy,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? EresPalette.darkSurface : EresPalette.white,
        indicatorColor: scheme.primary.withValues(alpha: 0.16),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
      ),
      dividerColor: scheme.outline.withValues(alpha: 0.25),
      visualDensity: VisualDensity.standard,
    );
  }
}
