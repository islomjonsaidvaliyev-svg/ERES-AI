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
}
