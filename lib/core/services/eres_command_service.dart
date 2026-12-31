import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'local_reminder_service.dart';

/// One local command router shared by typed chat and recognized voice input.
class EresCommandService {
  static const _memoryKey = 'eres_where_memory_v1';
  static const _automationKey = 'eres_automation_settings_v1';
  static const _focusUntilKey = 'eres_command_focus_until_v1';
  static const _focusNotificationId = 918271;

  final Random _random;
  int? _quizAnswer;
  int _quizScore = 0;
  int _quizCount = 0;
  DateTime? _focusUntil;

  EresCommandService({Random? random}) : _random = random ?? Random();

  static String normalize(String input) => input
      .toLowerCase()
      .replaceAll('’', "'")
      .replaceAll('‘', "'")
      .replaceAll('ʻ', "'")
      .replaceAll('ʼ', "'")
      .replaceAll(',', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceFirst(RegExp(r'[?!.,]+$'), '');

  Future<String?> handle(String rawInput) async {
    final input = normalize(rawInput);
    if (input.isEmpty) return null;

    if (_contains(input, [
      "eres to'xta",
      "hammasini to'xtat",
      "barcha rejimlarni o'chir",
    ])) {
      await _stopAll();
      _focusUntil = null;
      _quizAnswer = null;
      _quizScore = 0;
      _quizCount = 0;
      return 'Bajarildi. ERES avtomatik rejimlari o‘chirildi va fokus sessiyasi to‘xtatildi.';
    }

    if (_contains(input, [
          'kalit qayerda',
          "qayerga qo'ydim",
          'qayerga qoydim',
          'qayerda qoldirdim',
          'qayerga joyladim',
        ]) ||
        input.endsWith(' qayerda')) {
      return _findMemory(_extractObject(input));
    }

    if (_contains(input, [
      'eslab qol',
      'xotiraga saqla',
      'yodda saqla',
      'joyini eslab qol',
    ])) {
      final note = _extractAfterRaw(rawInput, [
        'eslab qol',
        'xotiraga saqla',
        'yodda saqla',
        'joyini eslab qol',
      ]);
      if (note.isEmpty) {
        return 'Nimani eslab qolay? Masalan: “Kalitni javon ustiga qo‘ydim”.';
      }
      return _saveMemory(note);
    }

    if (_contains(input, [
      'fokusni boshla',
      'diqqat rejimini yoq',
      'diqqatni jamla',
      'daqiqalik fokus',
      'fokus taymer',
    ])) {
      final match = RegExp(r'(\d{1,3})\s*(daqiqa|minut)').firstMatch(input);
      final minutes = (match == null ? 25 : int.tryParse(match.group(1)!)) ?? 25;
      if (minutes < 1 || minutes > 180) {
        return 'Fokus davomiyligi 1 dan 180 daqiqagacha bo‘lishi kerak.';
      }
      final until = DateTime.now().add(Duration(minutes: minutes));
      _focusUntil = until;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_focusUntilKey, until.millisecondsSinceEpoch);
      try {
        await _cancelFocusNotification();
        await LocalReminderService.instance.schedule(
          id: _focusNotificationId,
          title: 'ERES fokus vaqti tugadi',
          body: 'Qisqa tanaffus qiling. Keyin davom etishingiz mumkin.',
          scheduledAt: until,
        );
        return '${minutes} daqiqalik fokus boshlandi. Tugaganda ERES bildirishnoma yuboradi.';
      } catch (_) {
        return '${minutes} daqiqalik fokus boshlandi. Bildirishnoma ruxsati yoki Android cheklovi sababli yakuniy signal kafolatlanmaydi.';
      }
    }

    if (_contains(input, [
      'fokus holati',
      'qancha vaqt qoldi',
      'taymer holati',
    ])) {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getInt(_focusUntilKey);
      final until = _focusUntil ??
          (saved == null ? null : DateTime.fromMillisecondsSinceEpoch(saved));
      if (until == null) return 'Hozir faol fokus sessiyasi yo‘q.';
      _focusUntil = until;
      final seconds = until.difference(DateTime.now()).inSeconds;
      if (seconds <= 0) {
        _focusUntil = null;
        await prefs.remove(_focusUntilKey);
        return 'Fokus vaqti tugadi. Qisqa tanaffus qiling.';
      }
      return 'Fokusda yana ${seconds ~/ 60} daqiqa ${seconds % 60} soniya qoldi.';
    }

    if (_contains(input, [
      "fokusni to'xtat",
      "taymerni to'xtat",
      'fokus pauza',
    ])) {
      _focusUntil = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_focusUntilKey);
      await _cancelFocusNotification();
      return 'Fokus taymeri to‘xtatildi.';
    }

    if (_contains(input, ['zar tashla', 'kubik tashla', 'dado tashla'])) {
      return 'Zar natijasi: ${_random.nextInt(6) + 1}.';
    }

    if (_contains(input, [
      'tanga tashla',
      'tanga aylantir',
      "qur'a tashla",
      'gerb yoki raqam',
    ])) {
      return 'Tanga natijasi: ${_random.nextBool() ? 'Gerb' : 'Raqam'}. Bu tasodifiy natija; muhim qarorni faqat qur’aga topshirmang.';
    }

    if (input.contains('viktorinani qayta boshla')) {
      _quizAnswer = null;
      _quizScore = 0;
      _quizCount = 0;
      return 'Zakovat yangidan boshlandi. “Zakovat savoli ber” deb ayting.';
    }

    if (_contains(input, [
      'zakovat savoli',
      "meni sinab ko'r",
      'viktorinani boshla',
      'savol ber',
    ])) {
      const questions = <({String question, String answer, String why})>[
        (question: '12 × 8 nechaga teng?', answer: '96', why: '12 × 8 = 96.'),
        (question: 'Suvning kimyoviy formulasi nima?', answer: 'H2O', why: 'Suv H₂O formulasi bilan ifodalanadi.'),
        (question: 'Quyosh qaysi tomondan chiqadi?', answer: 'Sharq', why: 'Quyosh sharqdan chiqadi.'),
        (question: 'Ingliz tilida “kitob” nima?', answer: 'Book', why: 'Book — kitob.'),
      ];
      if (_quizCount == 0) _quizScore = 0;
      final item = questions[_random.nextInt(questions.length)];
      _quizAnswer = questions.indexOf(item);
      return 'Zakovat savoli: ${item.question} Javobingizni ayting yoki yozing.';
    }

    if (_quizAnswer != null) {
      const answers = ['96', 'h2o', 'sharq', 'book'];
      const explanations = [
        '12 × 8 = 96.',
        'Suv H₂O formulasi bilan ifodalanadi.',
        'Quyosh sharqdan chiqadi.',
        'Book — kitob.',
      ];
      final index = _quizAnswer!;
      final answer = normalize(rawInput).replaceAll(RegExp(r'[^a-z0-9]'), '');
      final correct =
          answer == answers[index].replaceAll(RegExp(r'[^a-z0-9]'), '');
      _quizAnswer = null;
      _quizCount++;
      if (correct) _quizScore++;
      return correct
          ? 'To‘g‘ri! ${explanations[index]} Ball: $_quizScore/$_quizCount.'
          : 'Bu safar to‘g‘ri emas. Javob: ${answers[index]}. ${explanations[index]} Ball: $_quizScore/$_quizCount.';
    }

    if (_contains(input, [
      'kayfiyatim quvnoq',
      'kayfiyatim tinch',
      'diqqat uchun musiqa',
      'ruhlantiruvchi musiqa',
      'kayfiyatim charchagan',
      'musiqa tavsiya',
    ])) {
      if (input.contains('quvnoq')) {
        return 'Quvnoq kayfiyat uchun yengil pop yoki upbeat instrumental mos kelishi mumkin.';
      }
      if (input.contains('tinch')) {
        return 'Tinch kayfiyat uchun ambient yoki sokin pianino tavsiya qilaman.';
      }
      if (input.contains('diqqat')) {
        return 'Diqqat uchun lyricsiz lo-fi yoki instrumentalni sinab ko‘ring.';
      }
      if (input.contains('ruhlantiruvchi')) {
        return 'Ruhlantiruvchi kayfiyat uchun energetik instrumental mos.';
      }
      if (input.contains('charchagan')) {
        return 'Charchoq paytida sokin akustik yoki tabiat tovushlari mos kelishi mumkin.';
      }
      return 'Qaysi kayfiyatdasiz: quvnoq, tinch, diqqat, ruhlantiruvchi yoki charchagan?';
    }

    const modePhrases = {
      'morning': ['ertalabki rejimni yoq', "ertalabki rejimni o'chir"],
      'sleep': ['uyqu rejimini yoq', "uyqu rejimini o'chir"],
      'location': ['joylashuv rejimini yoq', "joylashuv rejimini o'chir"],
      'battery': ['batareya rejimini yoq', "batareya rejimini o'chir"],
      'notifications': [
        'bildirishnoma rejimini yoq',
        "bildirishnoma rejimini o'chir",
      ],
    };
    for (final entry in modePhrases.entries) {
      if (input.contains(entry.value[0])) {
        return _setAutomationPreference(entry.key, true);
      }
      if (input.contains(entry.value[1])) {
        return _setAutomationPreference(entry.key, false);
      }
    }

    return null;
  }

  bool _contains(String input, List<String> phrases) =>
      phrases.any(input.contains);

  String _extractAfterRaw(String rawInput, List<String> triggers) {
    final lower = rawInput.toLowerCase();
    for (final trigger in triggers) {
      final index = lower.indexOf(trigger);
      if (index >= 0) {
        return rawInput
            .substring(index + trigger.length)
            .replaceFirst(RegExp(r'^[ :,-]+'), '')
            .trim();
      }
    }
    return '';
  }

  String _extractAfter(String input, List<String> triggers) {
    for (final trigger in triggers) {
      final index = input.indexOf(trigger);
      if (index >= 0) {
        return input
            .substring(index + trigger.length)
            .replaceFirst(RegExp(r'^[ :,-]+'), '')
            .trim();
      }
    }
    return '';
  }

  String _extractObject(String input) {
    for (final phrase in [
      'kalit qayerda',
      "qayerga qo'ydim",
      'qayerga qoydim',
      'qayerda qoldirdim',
      'qayerga joyladim',
    ]) {
      if (input.contains(phrase)) {
        final prefix =
            input.substring(0, input.indexOf(phrase)).replaceAll('eres', '').trim();
        if (prefix.isNotEmpty) return prefix;
        if (phrase == 'kalit qayerda') return 'kalit';
      }
    }
    if (input.endsWith(' qayerda')) {
      return input
          .substring(0, input.length - ' qayerda'.length)
          .replaceAll('eres', '')
          .trim();
    }
    return '';
  }

  Future<String> _saveMemory(String note) async {
    final prefs = await SharedPreferences.getInstance();
    List<dynamic> items;
    try {
      items = List<dynamic>.from(
        jsonDecode(prefs.getString(_memoryKey) ?? '[]'),
      );
    } catch (_) {
      items = [];
    }
    items.insert(0, {
      'note': note,
      'createdAt': DateTime.now().toIso8601String(),
    });
    if (items.length > 100) items = items.take(100).toList();
    await prefs.setString(_memoryKey, jsonEncode(items));
    return 'Eslab qoldim: ${note}';
  }

  Future<String> _findMemory(String query) async {
    final prefs = await SharedPreferences.getInstance();
    List<dynamic> items;
    try {
      items = List<dynamic>.from(
        jsonDecode(prefs.getString(_memoryKey) ?? '[]'),
      );
    } catch (_) {
      items = [];
    }
    final terms =
        query.isEmpty ? <String>[] : query.split(' ').where((e) => e.length > 2).toList();
    final matches = items.where((item) {
      if (item is! Map || item['note'] is! String) return false;
      final note = normalize(item['note'] as String);
      return terms.isEmpty || terms.any((term) =>
          note.contains(term) ||
          note.split(' ').any((word) => word.startsWith(term)));
    }).take(5).toList();
    if (matches.isEmpty) {
      return 'Bu haqda saqlangan eslatma topilmadi. Avval “ERES, eslab qol: ...” deb ayting.';
    }
    return 'Xotiradan topdim:\n${matches.map((item) => '• ${item['note']}').join('\n')}';
  }

  Future<String> _setAutomationPreference(String key, bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> settings;
    try {
      settings = Map<String, dynamic>.from(
        jsonDecode(prefs.getString(_automationKey) ?? '{}'),
      );
    } catch (_) {
      settings = {};
    }
    final modes = Map<String, dynamic>.from(
      settings['modes'] is Map ? settings['modes'] as Map : {},
    );
    modes[key] = enabled;
    settings['modes'] = modes;
    settings['enabled'] = settings['enabled'] != false;
    await prefs.setString(_automationKey, jsonEncode(settings));
    const names = {
      'morning': 'ertalabki',
      'sleep': 'uyqu',
      'location': 'joylashuv',
      'battery': 'batareya',
      'notifications': 'bildirishnoma',
    };
    return '${names[key]} rejimi sozlamasi ${enabled ? 'yoqildi' : 'o‘chirildi'}. Bu faqat sozlama; Android hodisa integratsiyasi hali ulanmagan.';
  }

  Future<void> _cancelFocusNotification() async {
    try {
      await LocalReminderService.instance.cancel(_focusNotificationId);
    } catch (_) {
      // Keep commands safe if notifications are unavailable.
    }
  }

  Future<void> _stopAll() async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> settings;
    try {
      settings = Map<String, dynamic>.from(
        jsonDecode(prefs.getString(_automationKey) ?? '{}'),
      );
    } catch (_) {
      settings = {};
    }
    settings['enabled'] = false;
    settings['modes'] = <String, bool>{
      'morning': false,
      'sleep': false,
      'location': false,
      'battery': false,
      'notifications': false,
    };
    await prefs.setString(_automationKey, jsonEncode(settings));
    await prefs.remove(_focusUntilKey);
    await _cancelFocusNotification();
  }
}
