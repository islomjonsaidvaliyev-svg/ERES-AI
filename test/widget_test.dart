import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eres/main.dart';
import 'package:eres/services/eres_settings.dart';
import 'package:eres/services/eres_memory_service.dart';
import 'package:eres/services/eres_task_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('ERES home renders local brain mode and core controls', (tester) async {
    final settings = EresSettings(await SharedPreferences.getInstance());
    await tester.pumpWidget(EresApp(settings: settings));
    expect(find.text('ERES'), findsOneWidget);
    expect(find.text('Local AI rejimi'), findsOneWidget);
    expect(find.text('Faol miya'), findsOneWidget);
  });

  testWidgets('Capability center lists ten capability areas', (tester) async {
    final settings = EresSettings(await SharedPreferences.getInstance());
    await tester.pumpWidget(MaterialApp(home: CapabilityCenterPage(settings: settings)));
    await tester.pumpAndSettle();
    expect(find.text('Mikrofon'), findsOneWidget);
    expect(find.textContaining('Whisper'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -720));
    await tester.pumpAndSettle();
    expect(find.textContaining('CAM++'), findsOneWidget);
    expect(find.textContaining('ERES, eshit!'), findsOneWidget);
    expect(find.textContaining('GTCRN'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -720));
    await tester.pumpAndSettle();
    expect(find.textContaining('OCR'), findsWidgets);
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

  test('conversation memory persists and clears locally', () async {
    final memory = EresMemoryService();
    await memory.save([
      {'role': 'user', 'text': 'Salom'},
      {'role': 'assistant', 'text': 'Va alaykum assalom'},
      {'role': 'error', 'text': 'This should not persist'},
    ]);
    final loaded = await memory.load();
    expect(loaded, hasLength(2));
    expect(loaded.first['text'], 'Salom');
    await memory.clear();
    expect(await memory.load(), isEmpty);
  });
}


  test('local tasks can be added, completed and deleted', () async {
    final service = EresTaskService();
    final task = await service.add('Sinov vazifasi');
    expect((await service.load()).single.title, 'Sinov vazifasi');
    await service.setDone(task.id, true);
    expect((await service.load()).single.done, isTrue);
    await service.delete(task.id);
    expect(await service.load(), isEmpty);
  });
