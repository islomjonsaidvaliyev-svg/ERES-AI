import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/main.dart';

void main() {
  testWidgets('ERES Arctic home exposes its core dashboard', (tester) async {
    tester.view.physicalSize = const ui.Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EresApp());
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('ERES'), findsOneWidget);
    expect(find.text('ASSALOMU ALAYKUM'), findsOneWidget);
    expect(find.text('ERES TAYYOR'), findsOneWidget);
    expect(find.text('ISH MAYDONI'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Vision AI'), 180);
    expect(find.text('Vision AI'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Tasks & Reminders'), 180);
    expect(find.text('Tasks & Reminders'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('ERES TIZIM HOLATI'), 180);
    expect(find.text('ERES TIZIM HOLATI'), findsOneWidget);
    expect(find.text('LOCAL-FIRST'), findsOneWidget);
  });
}
