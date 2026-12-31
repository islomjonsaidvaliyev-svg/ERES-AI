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
    await tester.pumpWidget(MaterialApp(home: CapabilityCenterPage(settings: settings)));
    await tester.pumpAndSettle();
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.textContaining('CAM++'), 260, scrollable: scrollable);
    await tester.scrollUntilVisible(find.textContaining('ERES, eshit!'), 260, scrollable: scrollable);
    await tester.scrollUntilVisible(find.textContaining('GTCRN'), 260, scrollable: scrollable);
    await tester.scrollUntilVisible(find.textContaining('OCR'), 260, scrollable: scrollable);
    expect(find.text('Mikrofon'), findsOneWidget);
    expect(find.textContaining('GigaAM'), findsOneWidget);
    expect(find.textContaining('CAM++'), findsOneWidget);
    expect(find.textContaining('ERES, eshit!'), findsOneWidget);
    expect(find.textContaining('GTCRN'), findsOneWidget);
    expect(find.textContaining('OCR'), findsOneWidget);
  });

  test('user preferences persist in the settings store', () async {
    final settings = EresSettings(await SharedPreferences.getInstance());
    await settings.setLiveIslandEnabled(true);
    await settings.setShowResponsePreview(true);
    await settings.setVoiceAnimation(false);
    await settings.setPreferredBrain('cloud');
    expect(settings.liveIslandEnabled, isTrue);
    expect(settings.showResponsePreview, isTrue);
    expect(settings.voiceAnimation, isFalse);
    expect(settings.preferredBrain, 'cloud');
  });
}
