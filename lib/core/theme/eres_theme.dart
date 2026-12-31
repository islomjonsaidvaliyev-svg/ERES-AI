import 'package:flutter/material.dart';
import 'eres_colors.dart';

abstract final class EresTheme {
  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: EresColors.electricViolet,
      brightness: Brightness.dark,
    ).copyWith(
      primary: EresColors.electricViolet,
      onPrimary: EresColors.pureWhite,
      secondary: EresColors.deepIndigoViolet,
      onSecondary: EresColors.pureWhite,
      surface: EresColors.charcoalSurface,
      onSurface: EresColors.pureWhite,
      error: EresColors.coralRed,
      onError: EresColors.pureWhite,
      outline: EresColors.slateBorder,
    );

    return ThemeData.dark(useMaterial3: true).copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: EresColors.obsidianBlack,
      canvasColor: EresColors.obsidianBlack,
      dividerColor: EresColors.slateBorder,
      splashColor: EresColors.electricViolet.withValues(alpha: 0.12),
      highlightColor: EresColors.electricViolet.withValues(alpha: 0.06),
      appBarTheme: const AppBarTheme(
        backgroundColor: EresColors.obsidianBlack,
        foregroundColor: EresColors.pureWhite,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: EresColors.charcoalSurface,
        indicatorColor: EresColors.deepIndigoViolet.withValues(alpha: 0.72),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            color: selected ? EresColors.pureWhite : EresColors.mutedGray,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? EresColors.pureWhite : EresColors.mutedGray,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: EresColors.charcoalSurface,
        hintStyle: const TextStyle(color: EresColors.mutedGray),
        labelStyle: const TextStyle(color: EresColors.neutralStone),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: EresColors.slateBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: EresColors.electricViolet, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: EresColors.coralRed),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: EresColors.elevatedSurface,
        contentTextStyle: TextStyle(color: EresColors.pureWhite),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
