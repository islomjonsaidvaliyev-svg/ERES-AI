import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/app/eres_app.dart';

void main() {
  testWidgets('ERES boots the new Home foundation', (tester) async {
    await tester.pumpWidget(const EresApp());

    expect(find.text('ERES'), findsOneWidget);
    expect(find.text('Bugun nimadan boshlaymiz?'), findsOneWidget);
    expect(find.text('ERES CORE'), findsOneWidget);
    expect(find.text('Tinch holat'), findsOneWidget);
    expect(find.text('Suhbatni boshlash'), findsOneWidget);
  });

  testWidgets('Home action navigates to Chat placeholder', (tester) async {
    await tester.pumpWidget(const EresApp());

    await tester.tap(find.text('Suhbatni boshlash'));
    await tester.pumpAndSettle();

    expect(find.text('AI Brain moduli keyingi bosqichda ulanadi.'),
        findsOneWidget);
  });

  testWidgets('main navigation exposes five primary destinations',
      (tester) async {
    await tester.pumpWidget(const EresApp());

    for (final label in ['Home', 'Chat', 'Core', 'Workspace', 'Settings']) {
      expect(find.text(label), findsOneWidget);
    }
  });
}
