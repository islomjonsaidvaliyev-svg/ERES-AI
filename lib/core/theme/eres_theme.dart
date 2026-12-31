import 'package:flutter/material.dart';

/// Semantic ERES color tokens. Prefer these through ThemeData in feature UI.
abstract final class EresColors {
  // Arctic Blue dark palette.
  static const deep = Color(0xFF0B1018);
  static const surfaceDark = Color(0xFF182433);
  static const surfaceRaisedDark = Color(0xFF213247);
  static const textPrimaryDark = Color(0xFFD9F2FF);
  static const textSecondaryDark = Color(0xFF8FA9BC);
  static const primaryDark = Color(0xFF8BD8FF);
  static const onPrimaryDark = Color(0xFF0B1018);
  static const outlineDark = Color(0xFF42627B);

  // Arctic Blue light palette.
  static const lightCanvas = Color(0xFFF2F8FC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceRaised = Color(0xFFE8F3FA);
  static const textPrimaryLight = Color(0xFF102131);
  static const textSecondaryLight = Color(0xFF526B7A);
  static const primaryLight = Color(0xFF246B91);
  static const onPrimaryLight = Color(0xFFFFFFFF);
  static const outlineLight = Color(0xFF668397);

  // Semantic status colors. Pair every status color with text/icon semantics.
  static const successLight = Color(0xFF1D7657);
  static const successDark = Color(0xFF70CBA8);
  static const warningLight = Color(0xFF8A5A10);
  static const warningDark = Color(0xFFF2C66D);
  static const errorLight = Color(0xFFB42332);
  static const errorDark = Color(0xFFFF737D);
  static const listeningLight = Color(0xFF246B91);
  static const listeningDark = Color(0xFF8BD8FF);
}

abstract final class EresSpacing {
  static const x1 = 4.0;
  static const x2 = 8.0;
  static const x3 = 12.0;
  static const x4 = 16.0;
  static const x5 = 20.0;
  static const x6 = 24.0;
  static const x8 = 32.0;
  static const x10 = 40.0;
}

abstract final class EresRadii {
  static const small = 10.0;
  static const medium = 14.0;
  static const large = 18.0;
  static const panel = 22.0;
  static const hero = 28.0;
}

abstract final class EresMotion {
  static const micro = Duration(milliseconds: 160);
  static const standard = Duration(milliseconds: 280);
  static const signature = Duration(milliseconds: 800);
}

abstract final class EresTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final background = isDark ? EresColors.deep : EresColors.lightCanvas;
    final surface = isDark ? EresColors.surfaceDark : EresColors.lightSurface;
    final elevated = isDark
        ? EresColors.surfaceRaisedDark
        : EresColors.lightSurfaceRaised;
    final foreground = isDark
        ? EresColors.textPrimaryDark
        : EresColors.textPrimaryLight;
    final secondary = isDark
        ? EresColors.textSecondaryDark
        : EresColors.textSecondaryLight;
    final primary = isDark
        ? EresColors.primaryDark
        : EresColors.primaryLight;
    final onPrimary = isDark
        ? EresColors.onPrimaryDark
        : EresColors.onPrimaryLight;
    final outline = isDark
        ? EresColors.outlineDark
        : EresColors.outlineLight;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: isDark
          ? EresColors.primaryDark
          : const Color(0xFF536B8A),
      onSecondary: isDark
          ? EresColors.onPrimaryDark
          : EresColors.onPrimaryLight,
      error: isDark ? EresColors.errorDark : EresColors.errorLight,
      onError: isDark ? EresColors.deep : Colors.white,
      surface: surface,
      onSurface: foreground,
      surfaceContainerHighest: elevated,
      onSurfaceVariant: secondary,
      outline: outline,
      outlineVariant: outline.withValues(alpha: .45),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: isDark ? EresColors.lightSurface : EresColors.surfaceDark,
      onInverseSurface:
          isDark ? EresColors.textPrimaryLight : EresColors.textPrimaryDark,
      inversePrimary:
          isDark ? EresColors.primaryLight : EresColors.primaryDark,
      tertiary: isDark
          ? const Color(0xFFB9C7FF)
          : const Color(0xFF52628A),
      onTertiary: isDark ? EresColors.deep : Colors.white,
      surfaceTint: primary,
    );

    final textTheme = (isDark
            ? ThemeData.dark(useMaterial3: true).textTheme
            : ThemeData.light(useMaterial3: true).textTheme)
        .apply(
      bodyColor: foreground,
      displayColor: foreground,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      fontFamily: 'Roboto',
      visualDensity: VisualDensity.standard,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: foreground,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withValues(alpha: isDark ? .22 : .14),
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: foreground,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EresRadii.panel),
          side: BorderSide(color: outline.withValues(alpha: .28)),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(
        color: outline.withValues(alpha: .35),
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: elevated,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: EresSpacing.x4,
          vertical: EresSpacing.x3,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EresRadii.medium),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EresRadii.medium),
          borderSide: BorderSide(color: outline.withValues(alpha: .65)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(EresRadii.medium),
          borderSide: BorderSide(color: primary, width: 1.6),
        ),
        labelStyle: TextStyle(color: secondary),
        hintStyle: TextStyle(color: secondary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(EresRadii.medium),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: foreground,
          minimumSize: const Size(48, 48),
          side: BorderSide(color: outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(EresRadii.medium),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: elevated,
        contentTextStyle: TextStyle(color: foreground),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(EresRadii.hero),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EresRadii.panel),
        ),
      ),
    );
  }
}
