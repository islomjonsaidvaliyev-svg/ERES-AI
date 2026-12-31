import 'package:flutter/material.dart';

abstract final class EresPalette {
  // Dark surfaces — deep graphite with a cool blue undertone.
  static const ink = Color(0xFF0A111A);
  static const darkSurface = Color(0xFF131F2C);
  static const darkRaised = Color(0xFF1B2B3B);
  static const darkElevated = Color(0xFF22364A);
  static const ice = Color(0xFF91D9FF);
  static const iceText = Color(0xFFE4F5FF);
  static const mutedDark = Color(0xFFA2B7C7);
  static const outlineDark = Color(0xFF405B70);

  // Light surfaces — cool white, soft blue-grey and restrained lavender.
  static const canvas = Color(0xFFF3F7FB);
  static const white = Color(0xFFFFFFFF);
  static const lightRaised = Color(0xFFEAF2F9);
  static const lightLavender = Color(0xFFF0EEFA);
  static const navy = Color(0xFF142638);
  static const mutedLight = Color(0xFF536B7D);
  static const blue = Color(0xFF246B91);
  static const lavender = Color(0xFF6E70A8);
  static const outlineLight = Color(0xFF7890A1);

  // Status roles are intentionally distinct from the brand accent.
  static const success = Color(0xFF27815E);
  static const warning = Color(0xFF9A671B);
  static const error = Color(0xFFB7464E);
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
      secondary: isDark ? const Color(0xFFC0BDF2) : EresPalette.lavender,
      onSecondary: isDark ? EresPalette.ink : EresPalette.white,
      surface: isDark ? EresPalette.darkSurface : EresPalette.white,
      onSurface: isDark ? EresPalette.iceText : EresPalette.navy,
      surfaceContainerHighest:
          isDark ? EresPalette.darkElevated : EresPalette.lightRaised,
      outline: isDark ? EresPalette.outlineDark : EresPalette.outlineLight,
      error: isDark ? const Color(0xFFFF9298) : EresPalette.error,
    );

    final textTheme = (isDark
            ? ThemeData.dark(useMaterial3: true)
            : ThemeData.light(useMaterial3: true))
        .textTheme
        .apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        )
        .copyWith(
          headlineLarge: TextStyle(
            color: scheme.onSurface,
            fontSize: 32,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.1,
          ),
          headlineMedium: TextStyle(
            color: scheme.onSurface,
            fontSize: 27,
            height: 1.16,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.7,
          ),
          titleLarge: TextStyle(
            color: scheme.onSurface,
            fontSize: 20,
            height: 1.25,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: TextStyle(
            color: scheme.onSurface,
            fontSize: 16,
            height: 1.3,
            fontWeight: FontWeight.w650,
          ),
          bodyLarge: TextStyle(
            color: scheme.onSurface,
            fontSize: 15,
            height: 1.45,
          ),
          bodyMedium: TextStyle(
            color: scheme.onSurface,
            fontSize: 14,
            height: 1.45,
          ),
          labelLarge: TextStyle(
            color: scheme.onSurface,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor:
          isDark ? EresPalette.ink : EresPalette.canvas,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? EresPalette.ink : EresPalette.canvas,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? EresPalette.darkSurface : EresPalette.white,
        indicatorColor: scheme.primary.withValues(alpha: 0.15),
        elevation: 0,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark ? EresPalette.darkSurface : EresPalette.white,
        indicatorColor: scheme.primary.withValues(alpha: 0.15),
        selectedIconTheme: IconThemeData(color: scheme.primary),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      dividerColor: scheme.outline.withValues(alpha: 0.22),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
