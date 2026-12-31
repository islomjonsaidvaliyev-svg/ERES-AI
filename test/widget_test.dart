import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/main.dart';

void main() {
  testWidgets('ERES animated home exposes its core features', (tester) async {
    tester.view.physicalSize = const ui.Size(430, 900);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const ui.AccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(const EresApp());
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('ERES'), findsOneWidget);
    expect(find.text('Nima yordam kerak?'), findsOneWidget);
    expect(find.text('Hey ERES — fon ovozli boshqaruv'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('TEZKOR FUNKSIYALAR'), 220);
    expect(find.text('TEZKOR FUNKSIYALAR'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Vision AI'), 160);
    expect(find.text('Vision AI'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Ilovalar'), 160);
    expect(find.text('Ilovalar'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Xotira'), 160);
    expect(find.text('Xotira'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Eslatmalar'), 160);
    expect(find.text('Eslatmalar'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('AI Chat'), 160);
    expect(find.text('AI Chat'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('KUNLIK YORDAMCHILAR'), 220);
    expect(find.text('Daily Planner'), findsOneWidget);
    expect(find.text('Focus Timer'), findsOneWidget);
    expect(find.text('Quick Tools'), findsOneWidget);

    await tester.tap(find.text('Daily Planner'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Daily Planner'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.scrollUntilVisible(find.text('Focus Timer'), 220);
    await tester.tap(find.text('Focus Timer'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Focus Timer'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.scrollUntilVisible(find.text('Quick Tools'), 220);
    await tester.tap(find.text('Quick Tools'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Quick Tools'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.scrollUntilVisible(find.text('ERES Productivity'), 220);
    await tester.tap(find.text('ERES Productivity'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('ERES Hub'), findsOneWidget);
    expect(find.text('Clipboard'), findsOneWidget);
    expect(find.text('Quick'), findsOneWidget);
    expect(find.text('Apps'), findsOneWidget);
  });
}
