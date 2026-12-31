import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eres_stage1_preview/main.dart';

void main() {
  testWidgets('Home renders ERES identity, brain selector and Orb state', (tester) async {
    await tester.pumpWidget(const EresPreviewApp());
    expect(find.text('ERES'), findsOneWidget);
    expect(find.text('Faol miya'), findsOneWidget);
    expect(find.text('Tayyor'), findsOneWidget);
    expect(find.text('Ish maydoni'), findsOneWidget);
  });

  testWidgets('Orb state controls update the visible state label', (tester) async {
    await tester.pumpWidget(const EresPreviewApp());
    await tester.tap(find.text('Tinglayapti').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Tinglayapti'), findsWidgets);
  });

  testWidgets('theme toggle remains available', (tester) async {
    await tester.pumpWidget(const EresPreviewApp());
    expect(find.byTooltip('Light rejim'), findsOneWidget);
    await tester.tap(find.byTooltip('Light rejim'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byTooltip('Dark rejim'), findsOneWidget);
  });

  testWidgets('AI capability center exposes voice, OCR, screen and cloud settings', (tester) async {
    await tester.pumpWidget(const EresPreviewApp());
    await tester.ensureVisible(find.text('AI imkoniyatlari va Live Island'));
    await tester.tap(find.text('AI imkoniyatlari va Live Island'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('ERES diagnostikasi'), findsOneWidget);
    expect(find.textContaining('GigaAM'), findsOneWidget);
    expect(find.textContaining('CAM++'), findsOneWidget);
    expect(find.textContaining('ERES, eshit'), findsOneWidget);
    expect(find.textContaining('GTCRN'), findsOneWidget);
    expect(find.textContaining('OCR'), findsOneWidget);
    expect(find.text('ERES LIVE ISLAND'), findsOneWidget);
  });

  testWidgets('Live Island settings can be changed in the preview', (tester) async {
    await tester.pumpWidget(const EresPreviewApp());
    await tester.ensureVisible(find.text('AI imkoniyatlari va Live Island'));
    await tester.tap(find.text('AI imkoniyatlari va Live Island'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.drag(find.byType(ListView), const Offset(0, -1400));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    final responseSwitch = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Javob matnini ko‘rsatish'),
    );
    expect(responseSwitch.value, isTrue);
    await tester.tap(find.text('Javob matnini ko‘rsatish'));
    await tester.pump(const Duration(milliseconds: 400));
    final changedSwitch = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Javob matnini ko‘rsatish'),
    );
    expect(changedSwitch.value, isFalse);
  });

}
