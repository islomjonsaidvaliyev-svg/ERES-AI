import 'package:eres_ai/core/motion/eres_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('EresPressable calls its action when tapped', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EresPressable(
            onTap: () => tapped = true,
            child: const Text('Run action'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Run action'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });

  testWidgets('EresPressable does not call disabled actions', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EresPressable(
            enabled: false,
            onTap: () => tapped = true,
            child: const Text('Disabled action'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Disabled action'));
    await tester.pumpAndSettle();

    expect(tapped, isFalse);
  });

  testWidgets('EresReveal is static when reduced motion is enabled', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const Scaffold(
            body: EresReveal(child: Text('Revealed content')),
          ),
        ),
      ),
    );

    expect(find.text('Revealed content'), findsOneWidget);
  });
}
