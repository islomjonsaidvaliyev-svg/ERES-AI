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
    });

    testWidgets('provides readable dark navigation defaults', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: EresTheme.dark,
          home: const Scaffold(
            body: Center(child: Text('ERES')),
            bottomNavigationBar: NavigationBar(
              destinations: [
                NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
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
