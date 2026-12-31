import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/core/motion/eres_core_fallback.dart';
import 'package:eres_ai/core/motion/eres_core_visual.dart';

void main() {
  group('ERES Core fallback', () {
    testWidgets('renders each of the seven runtime states', (tester) async {
      for (final state in EresCoreState.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: EresCoreFallback(state: state),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 40));
        expect(find.byType(EresCoreFallback), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('renders without motion when reduced motion is enabled', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: const Scaffold(
              body: EresCoreFallback(state: EresCoreState.listening),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 80));

      expect(find.byType(EresCoreFallback), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
