import 'package:flutter/material.dart';

/// ERES Arctic Blue design tokens.
abstract final class EresColors {
  static const deep = Color(0xFF0B1018);
  static const surface = Color(0xFF182433);
  static const raised = Color(0xFF213247);
  static const iceBlue = Color(0xFF8BD8FF);
  static const frost = Color(0xFFD9F2FF);
  static const frostWhite = Color(0xFFEAF7FF);
  static const lightCanvas = Color(0xFFF2F8FC);
  static const lightSurface = Color(0xDFFFFFFF);
  static const darkText = Color(0xFF102131);
  static const muted = Color(0xFF8FA9BC);
  static const outline = Color(0xFF42627B);
  static const success = Color(0xFF70CBA8);
  static const error = Color(0xFFFF737D);
}

abstract final class EresTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: EresColors.iceBlue,
      brightness: brightness,
      primary: EresColors.iceBlue,
      secondary: EresColors.frost,
      surface: dark ? EresColors.surface : EresColors.lightSurface,
      error: EresColors.error,
    );
    final foreground = dark ? EresColors.frostWhite : EresColors.darkText;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? EresColors.deep : EresColors.lightCanvas,
      fontFamily: 'Roboto',
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? EresColors.deep : EresColors.lightCanvas,
        foregroundColor: foreground,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: (dark ? EresColors.surface : Colors.white).withValues(alpha: .82),
        indicatorColor: EresColors.iceBlue.withValues(alpha: dark ? .20 : .25),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: foreground),
        ),
      ),
      cardTheme: CardThemeData(
        color: (dark ? EresColors.surface : Colors.white).withValues(alpha: .76),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: dark
                ? EresColors.iceBlue.withValues(alpha: .18)
                : EresColors.outline.withValues(alpha: .12),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: EresColors.iceBlue.withValues(alpha: dark ? .14 : .18),
        thickness: 1,
      ),
    );
  }
}
