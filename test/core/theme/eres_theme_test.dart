import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/core/theme/eres_colors.dart';
import 'package:eres_ai/core/theme/eres_theme.dart';

void main() {
  group('ERES Obsidian Violet theme', () {
    test('uses the approved dark palette', () {
      final theme = EresTheme.dark;
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, EresColors.obsidianBlack);
      expect(theme.colorScheme.primary, EresColors.electricViolet);
      expect(theme.colorScheme.error, EresColors.coralRed);
      expect(EresColors.neonMagenta, const Color(0xFFD938A8));
      expect(EresColors.obsidianBlack, const Color(0xFF060508));
      expect(EresColors.charcoalSurface, const Color(0xFF1A191D));
      expect(EresColors.slateBorder, const Color(0xFF2E2D33));
      expect(EresColors.mutedGray, const Color(0xFF8A8891));
      expect(EresColors.electricViolet, const Color(0xFF9B30FF));
      expect(EresColors.deepIndigoViolet, const Color(0xFF4A0E78));
      expect(EresColors.coralRed, const Color(0xFFFF4B4B));
      expect(EresColors.neutralStone, const Color(0xFFB8B8B8));
    });

    testWidgets('provides readable dark navigation defaults', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: EresTheme.dark,
          home: Scaffold(
            body: const Center(child: Text('ERES')),
            bottomNavigationBar: NavigationBar(
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.chat_outlined), label: 'Chat'),
              ],
            ),
          ),
        ),
      );
      expect(find.text('ERES'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
