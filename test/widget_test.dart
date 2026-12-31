import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/main.dart';

void main() {
  testWidgets('ERES animated home exposes its core features', (tester) async {
    tester.view.physicalSize = const ui.Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EresApp());
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('ERES'), findsOneWidget);
    expect(find.text('Nima yordam kerak?'), findsOneWidget);
    expect(find.text('Hey ERES — fon ovozli boshqaruv'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('TEZKOR FUNKSIYALAR'), 220);
    expect(find.text('TEZKOR FUNKSIYALAR'), findsOneWidget);
    expect(find.text('Vision AI'), findsOneWidget);
    expect(find.text('Ilovalar'), findsOneWidget);
    expect(find.text('Xotira'), findsOneWidget);
    expect(find.text('Eslatmalar'), findsOneWidget);
    expect(find.text('AI Chat'), findsOneWidget);
  });
}
