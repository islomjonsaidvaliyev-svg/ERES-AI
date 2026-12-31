import 'package:flutter_test/flutter_test.dart';
import 'package:eres_ai/main.dart';

void main() {
  testWidgets('ERES home screen renders', (tester) async {
    await tester.pumpWidget(const EresApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('ERES'), findsOneWidget);
    expect(find.text('What can I do for you?'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
  });
}
