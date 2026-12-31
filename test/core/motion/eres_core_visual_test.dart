import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/core/motion/eres_core_visual.dart';

void main() {
  group('ERES Core visual contract', () {
    test('exposes the agreed state names for the Rive View Model', () {
      expect(
        EresCoreState.values.map((state) => state.name).toList(),
        ['idle', 'listening', 'thinking', 'working', 'success', 'error', 'paused'],
      );
    });

    testWidgets('announces the current Core state accessibly', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: const Scaffold(
                body: EresCoreVisual(
                  state: EresCoreState.listening,
                  fallback: Text('Core fallback'),
                ),
              ),
            ),
          ),
        );

        expect(find.bySemanticsLabel('ERES Core: listening'), findsOneWidget);
        expect(find.text('Core fallback'), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('uses the accessible fallback when reduced motion is enabled', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: const Scaffold(
                body: EresCoreVisual(fallback: Text('Core fallback')),
              ),
            ),
          ),
        );

        expect(find.text('Core fallback'), findsOneWidget);
        expect(find.bySemanticsLabel('ERES Core: idle'), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    });
  });
}
