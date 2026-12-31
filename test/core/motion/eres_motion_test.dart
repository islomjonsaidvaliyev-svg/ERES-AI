import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/core/motion/eres_motion.dart';

void main() {
  group('ERES motion system', () {
    test('uses consistent motion durations', () {
      expect(EresMotion.instant.inMilliseconds, 90);
      expect(EresMotion.fast.inMilliseconds, 160);
      expect(EresMotion.normal.inMilliseconds, 240);
      expect(EresMotion.emphasized.inMilliseconds, 360);
      expect(EresMotion.page.inMilliseconds, 300);
    });

    testWidgets('respects reduced motion preference', (tester) async {
      late Duration resolvedDuration;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Builder(
              builder: (context) {
                resolvedDuration = EresMotion.duration(context, EresMotion.page);
                return const Scaffold(body: Text('Reduced motion'));
              },
            ),
          ),
        ),
      );

      expect(resolvedDuration, Duration.zero);
      expect(tester.takeException(), isNull);
    });

    testWidgets('pressable remains tappable with reduced motion', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: EresPressable(
                semanticLabel: 'Open chat',
                onTap: () => tapped = true,
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      expect(tapped, isTrue);
      expect(find.bySemanticsLabel('Open chat'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('status pulse renders as a static indicator with reduced motion', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: const Scaffold(
              body: EresStatusPulse(color: Colors.green, size: 10),
            ),
          ),
        ),
      );

      expect(find.byType(EresStatusPulse), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
