import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eres_ai/app/eres_app.dart';
import 'package:eres_ai/core/motion/eres_motion.dart';
import 'package:eres_ai/core/theme/eres_theme.dart';

void main() {
  group('ERES foundation', () {
    test('defines paired Material 3 themes', () {
      expect(EresTheme.light.brightness, Brightness.light);
      expect(EresTheme.dark.brightness, Brightness.dark);
      expect(EresTheme.light.useMaterial3, isTrue);
      expect(EresTheme.dark.useMaterial3, isTrue);
      expect(EresMotion.micro.inMilliseconds, 120);
      expect(EresMotion.standard.inMilliseconds, 260);
      expect(EresMotion.emphasis.inMilliseconds, 420);
    });

    testWidgets('boots Home and exposes the idle Core semantics',
        (tester) async {
      final semantics = tester.ensureSemantics();
      addTearDown(semantics.dispose);
      await tester.pumpWidget(const EresApp());
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('Xush kelibsiz.'), findsOneWidget);
      expect(find.text('ERES CORE'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'ERES Core. Tinch holat. Mikrofon faol emas.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('reduced-motion preference renders the Core without pulsing',
        (tester) async {
      final semantics = tester.ensureSemantics();
      addTearDown(semantics.dispose);
      await tester.pumpWidget(
        const MaterialApp(
          home: const MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: const EresCoreOrb(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.bySemanticsLabel(
          'ERES Core. Tinch holat. Mikrofon faol emas.',
        ),
        findsOneWidget,
      );
    });
  });
}
