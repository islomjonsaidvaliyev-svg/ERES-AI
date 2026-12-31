import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eres_ai/core/services/eres_command_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('EresCommandService', () {
    test('normalizes Uzbek apostrophes and whitespace', () {
      expect(EresCommandService.normalize('  ERES, TO‘XTA  '), "eres to'xta");
      expect(EresCommandService.normalize('kalit   qayerda'), 'kalit qayerda');
    });

    test('saves and finds user-entered location notes', () async {
      final service = EresCommandService(random: Random(1));
      expect(
        await service.handle('ERES, eslab qol: Kalitni javon ustiga qo‘ydim'),
        contains('Eslab qoldim'),
      );
      final result = await service.handle('Kalit qayerda?');
      expect(result, contains('Kalitni javon ustiga qo‘ydim'));
    });

    test('starts and reports a bounded focus session', () async {
      final service = EresCommandService(random: Random(1));
      expect(
        await service.handle('ERES, 5 daqiqalik fokusni boshla'),
        contains('5 daqiqalik fokus boshlandi'),
      );
      expect(await service.handle('ERES, fokus holati'), contains('Fokusda yana'));
      expect(await service.handle('ERES, fokusni to‘xtat'), contains('to‘xtatildi'));
      expect(
        await service.handle('ERES, fokus holati'),
        contains('faol fokus sessiyasi yo‘q'),
      );
    });

    test('rejects out-of-range focus durations', () async {
      final service = EresCommandService(random: Random(1));
      expect(
        await service.handle('ERES, 500 daqiqalik fokusni boshla'),
        contains('1 dan 180'),
      );
    });

    test('coin toss returns one of the two expected outcomes', () async {
      final service = EresCommandService(random: Random(2));
      final result = await service.handle('ERES, tanga tashla');
      expect(result, anyOf(contains('Gerb'), contains('Raqam')));
    });

    test('dice command returns a value from one through six', () async {
      final service = EresCommandService(random: Random(2));
      final result = await service.handle('ERES, zar tashla');
      expect(result, matches(RegExp(r'Zar natijasi: [1-6]\.')));
    });

    test('generic object lookup searches saved notes', () async {
      final service = EresCommandService(random: Random(1));
      await service.handle('Eslab qol: Hujjat ish stoli tortmasida');
      expect(
        await service.handle('Hujjat qayerda?'),
        contains('Hujjat ish stoli tortmasida'),
      );
    });

    test('mood command returns a relevant music suggestion', () async {
      final service = EresCommandService(random: Random(1));
      expect(await service.handle('ERES, kayfiyatim tinch'), contains('ambient'));
    });

    test('quiz starts and accepts the correct answer', () async {
      final service = EresCommandService(random: Random(0));
      final question = await service.handle('ERES, zakovat savoli ber');
      expect(question, contains('Zakovat savoli'));
      final questionText = question ?? '';
      final answer = questionText.contains('12 × 8')
          ? '96'
          : questionText.contains('kimyoviy formulasi')
              ? 'H2O'
              : questionText.contains('qaysi tomondan')
                  ? 'Sharq'
                  : 'Book';
      expect(await service.handle(answer), contains('To‘g‘ri'));
      expect(await service.handle('Zakovat savoli ber'), contains('Zakovat savoli'));
      expect(await service.handle('96'), contains('Ball: 1/2'));
    });

    test('automation voice command stores mode preference', () async {
      final service = EresCommandService(random: Random(1));
      expect(
        await service.handle('ERES, uyqu rejimini yoq'),
        contains('uyqu rejimi sozlamasi yoqildi'),
      );
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString('eres_automation_settings_v1'),
        contains('"sleep":true'),
      );
    });

    test('stop command disables all stored automation preferences', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'eres_automation_settings_v1',
        '{"enabled":true,"modes":{"battery":true}}',
      );
      final service = EresCommandService(random: Random(1));
      expect(await service.handle('ERES, TO‘XTA'), contains('o‘chirildi'));
      final settings = prefs.getString('eres_automation_settings_v1')!;
      expect(settings, contains('"enabled":false'));
      expect(settings, contains('"battery":false'));
    });

    test('unknown input falls through to the AI provider', () async {
      final service = EresCommandService(random: Random(1));
      expect(await service.handle('Bugun astronomiya haqida gaplashamizmi?'), isNull);
    });
  });
}
