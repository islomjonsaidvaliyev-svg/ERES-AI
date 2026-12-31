import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/core/theme/eres_theme.dart';

void main() {
  group('ERES semantic theme', () {
    test('provides paired light and dark themes', () {
      expect(EresTheme.light().brightness, Brightness.light);
      expect(EresTheme.dark().brightness, Brightness.dark);
      expect(EresTheme.light().useMaterial3, isTrue);
      expect(EresTheme.dark().useMaterial3, isTrue);
    });

    test('keeps the approved Arctic Blue semantic tokens stable', () {
      expect(EresColors.deep, const Color(0xFF0B1018));
      expect(EresColors.primaryDark, const Color(0xFF8BD8FF));
      expect(EresColors.lightCanvas, const Color(0xFFF2F8FC));
      expect(EresColors.primaryLight, const Color(0xFF246B91));
    });

    test('uses contrasting foreground and primary action colors', () {
      final light = EresTheme.light().colorScheme;
      final dark = EresTheme.dark().colorScheme;

      expect(light.onSurface, EresColors.textPrimaryLight);
      expect(light.primary, EresColors.primaryLight);
      expect(dark.onSurface, EresColors.textPrimaryDark);
      expect(dark.primary, EresColors.primaryDark);
    });
  });
}
