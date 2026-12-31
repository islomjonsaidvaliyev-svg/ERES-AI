import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/app/eres_app.dart';

void main() {
  testWidgets('ERES boots the redesigned Home foundation', (tester) async {
    await tester.pumpWidget(const EresApp());
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('ERES'), findsOneWidget);
    expect(find.text('Xush kelibsiz.'), findsOneWidget);
    expect(find.text('ERES CORE'), findsOneWidget);
    expect(find.text('Tinch holat'), findsOneWidget);
    expect(find.text('Mikrofon o‘chiq'), findsOneWidget);
    expect(find.text('AI Chat'), findsOneWidget);
    expect(find.text('Vision'), findsOneWidget);
  });

  testWidgets('Home Chat action opens the honest module placeholder',
      (tester) async {
    await tester.pumpWidget(const EresApp());
    await tester.pump(const Duration(milliseconds: 900));

    await tester.tap(find.text('AI Chat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 320));

    expect(find.text('AI Brain moduli keyingi bosqichda ulanadi.'),
        findsOneWidget);
  });

  testWidgets('Home settings action opens Settings', (tester) async {
    await tester.pumpWidget(const EresApp());
    await tester.pump(const Duration(milliseconds: 900));

    await tester.tap(find.byTooltip('Sozlamalar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 320));

    expect(find.text('Ilova sozlamalari keyingi bosqichda quriladi.'),
        findsOneWidget);
  });

  testWidgets('main navigation exposes five primary destinations',
      (tester) async {
    await tester.pumpWidget(const EresApp());
    await tester.pump(const Duration(milliseconds: 900));

    for (final label in ['Home', 'Chat', 'Core', 'Workspace', 'Settings']) {
      expect(find.text(label), findsOneWidget);
    }
  });
}
