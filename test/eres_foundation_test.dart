import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eres_ai/app/eres_app.dart';
import 'package:eres_ai/core/theme/eres_theme.dart';

void main() {
  group('ERES foundation', () {
    test('defines paired Material 3 themes', () {
      expect(EresTheme.light.brightness, Brightness.light);
      expect(EresTheme.dark.brightness, Brightness.dark);
      expect(EresTheme.light.useMaterial3, isTrue);
      expect(EresTheme.dark.useMaterial3, isTrue);
    });

    testWidgets('boots the new Home screen', (tester) async {
      await tester.pumpWidget(const EresApp());

      expect(find.text('ERES'), findsOneWidget);
      expect(find.text('Bugun nimadan boshlaymiz?'), findsOneWidget);
      expect(find.text('ERES CORE'), findsOneWidget);
      expect(find.text('Suhbatni boshlash'), findsOneWidget);
    });

    testWidgets('Home action opens the honest Chat placeholder', (tester) async {
      await tester.pumpWidget(const EresApp());

      await tester.tap(find.text('Suhbatni boshlash'));
      await tester.pumpAndSettle();

      expect(find.text('AI Brain moduli keyingi bosqichda ulanadi.'),
          findsOneWidget);
    });
  });
}
