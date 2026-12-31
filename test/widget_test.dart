import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eres/main.dart';
import 'package:eres/services/eres_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('ERES home renders honest disconnected model status', (tester) async {
    final settings = EresSettings(await SharedPreferences.getInstance());
    await tester.pumpWidget(EresApp(settings: settings));
    expect(find.text('ERES'), findsOneWidget);
    expect(find.text('AI modeli ulanmagan'), findsOneWidget);
    expect(find.text('Faol miya'), findsOneWidget);
  });

  testWidgets('Capability center lists ten capability areas', (tester) async {
    final settings = EresSettings(await SharedPreferences.getInstance());
    await tester.pumpWidget(EresApp(settings: settings));
    await tester.tap(find.text('Imkoniyatlar'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Mikrofon'), findsOneWidget);
    expect(find.textContaining('GigaAM'), findsOneWidget);
    expect(find.textContaining('CAM++'), findsOneWidget);
    expect(find.textContaining('ERES, eshit!'), findsOneWidget);
    expect(find.textContaining('GTCRN'), findsOneWidget);
    expect(find.textContaining('OCR'), findsOneWidget);
  });

  testWidgets('settings persist Live Island preference', (tester) async {
    final settings = EresSettings(await SharedPreferences.getInstance());
    await settings.setLiveIslandEnabled(true);
    expect(settings.liveIslandEnabled, isTrue);
    await tester.pumpWidget(EresApp(settings: settings));
    await tester.tap(find.text('Sozlama'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Live Island'), findsOneWidget);
  });
}
