import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/main.dart';

void main() {
  testWidgets('ERES home screen renders its primary content and actions', (tester) async {
    tester.view.physicalSize = const ui.Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EresApp());
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('ERES'), findsOneWidget);
    expect(find.text('What can I do for you?'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Quick actions'), 240);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Voice'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
  });
}
