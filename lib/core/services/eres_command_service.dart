import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';\n\nimport 'local_reminder_service.dart';

/// Handles small, deterministic ERES commands locally before an AI provider
/// is called. The same router is used for typed and recognized voice input.
class EresCommandService {
  static const _memoryKey = 'eres_where_memory_v1';
  static const _automationKey = 'eres_automation_settings_v1';\n  static const _focusUntilKey = 'eres_command_focus_until_v1';\n  static const _focusNotificationId = 918271;

  final Random _random;
  int? _quizAnswer;
  String? _quizQuestion;
  DateTime? _focusUntil;

  EresCommandService({Random? random}) : _random = random ?? Random();

  static String normalize(String input) => input
      .toLowerCase()
      .replaceAll('’', "'")
      .replaceAll('‘', "'")
      .replaceAll('ʻ', "'")
      .replaceAll('ʼ', "'")
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  Future<String?> handle(String rawInput) async {
    final input = normalize(rawInput);
    if (input.isEmpty) return null;

    if (_contains(input, ['eres to\'xta', 'eres, to\'xta', 'hammasini to\'xtat', 'barcha rejimlarni o\'chir'])) {
      await _stopAll();
      _focusUntil = null;
      _quizAnswer = null;
      _quizQuestion = null;
      return 'Bajarildi. ERES avtomatik rejimlari o‘chirildi va faol fokus sessiyasi to‘xtatildi.';
    }

    if (_contains(input, ['kalit qayerda', 'qayerga qo\'ydim', 'qayerga qoydim', 'qayerda qoldirdim', 'qayerga joyladim'])) {
      final query = _extractObject(input);
      return _findMemory(query);
    }
    if (_contains(input, ['eslab qol', 'xotiraga saqla', 'yodda saqla', 'joyini eslab qol'])) {
      final note = _extractAfter(input, ['eslab qol', 'xotiraga saqla', 'yodda saqla', 'joyini eslab qol']);
      if (note.isEmpty) return 'Nimani eslab qolay? Masalan: “Kalitni javon ustiga qo‘ydim”.';
      return _saveMemory(note);
    }

    if (_contains(input, ['fokusni boshla', 'diqqat rejimini yoq', 'diqqatni jamla', '25 daqiqalik fokus', 'fokus taymer'])) {
      final minutesMatch = RegExp(r'(\d{1,3})\s*(daqiqa|minut)').firstMatch(input);
      final minutes = (minutesMatch == null ? 25 : int.tryParse(minutesMatch.group(1)!)) ?? 25;
      if (minutes < 1 || minutes > 180) return 'Fokus davomiyligi 1 dan 180 daqiqagacha bo‘lishi kerak.';
      _focusUntil = DateTime.now().add(Duration(minutes: minutes));
      return '$minutes daqiqalik fokus boshlandi. Istalgan payt “ERES, fokus holati” deb so‘rashingiz mumkin.';
    }
    if (_contains(input, ['fokus holati', 'qancha vaqt qoldi', 'taymer holati'])) {
      final until = _focusUntil;
      if (until == null) return 'Hozir faol fokus sessiyasi yo‘q.';
      final seconds = until.difference(DateTime.now()).inSeconds;
      if (seconds <= 0) {
        _focusUntil = null;
        return 'Fokus vaqti tugadi. Qisqa tanaffus qiling.';
      }
      return 'Fokusda yana ${seconds ~/ 60} daqiqa ${seconds % 60} soniya qoldi.';
    }
    if (_contains(input, ['fokusni to\'xtat', 'taymerni to\'xtat', 'fokus pauza'])) {
      _focusUntil = null;
      return 'Fokus taymeri to‘xtatildi.';
    }

    if (_contains(input, ['tanga tashla', 'tanga aylantir', 'qur\'a tashla', 'gerb yoki raqam'])) {
      return 'Tanga natijasi: ${_random.nextBool() ? 'Gerb' : 'Raqam'}. Bu tasodifiy natija; muhim qarorni faqat qur’aga topshirmang.';
    }

    if (_contains(input, ['zakovat savoli', 'meni sinab ko\'r', 'viktorinani boshla', 'savol ber'])) {
      const questions = <Map<String, Object>>[
        {'q': '12 × 8 nechaga teng?', 'a': '96', 'why': '12 × 8 = 96.'},
        {'q': 'Suvning kimyoviy formulasi nima?', 'a': 'H2O', 'why': 'Suv H₂O formulasi bilan ifodalanadi.'},
        {'q': 'Quyosh qaysi tomondan chiqadi?', 'a': 'Sharq', 'why': 'Quyosh sharqdan chiqadi.'},
        {'q': 'Ingliz tilida “kitob” nima?', 'a': 'Book', 'why': 'Book — kitob.'},
      ];
      final item = questions[_random.nextInt(questions.length)];
      _quizQuestion = item['q'] as String;
      _quizAnswer = questions.indexOf(item);
      return 'Zakovat savoli: ${item['q']} Javobingizni ayting yoki yozing.';
    }
    if (_quizAnswer != null && _quizQuestion != null) {
      // A small answer matcher; it only consumes a reply while a quiz is active.
      const answers = ['96', 'h2o', 'sharq', 'book'];
      const explanations = ['12 × 8 = 96.', 'Suv H₂O formulasi bilan ifodalanadi.', 'Quyosh sharqdan chiqadi.', 'Book — kitob.'];
      final index = _quizAnswer!;
      final correct = normalize(rawInput).replaceAll(RegExp(r'[^a-z0-9]'), '') ==
          normalize(answers[index]).replaceAll(RegExp(r'[^a-z0-9]'), '');
      _quizAnswer = null;
      _quizQuestion = null;
      return correct ? 'To‘g‘ri! ${explanations[index]}' : 'Bu safar to‘g‘ri emas. Javob: ${answers[index]}. ${explanations[index]}';
    }

    if (_contains(input, ['kayfiyatim quvnoq', 'kayfiyatim tinch', 'diqqat uchun musiqa', 'ruhlantiruvchi musiqa', 'kayfiyatim charchagan', 'musiqa tavsiya'])) {
      if (input.contains('quvnoq')) return 'Quvnoq kayfiyat uchun yengil pop yoki upbeat instrumental mos kelishi mumkin.';
      if (input.contains('tinch')) return 'Tinch kayfiyat uchun ambient yoki sokin pianino tavsiya qilaman.';
      if (input.contains('diqqat')) return 'Diqqat uchun lyricsiz lo-fi yoki instrumentalni sinab ko‘ring.';
      if (input.contains('ruhlantiruvchi')) return 'Ruhlantiruvchi kayfiyat uchun energetik instrumental mos.';
      if (input.contains('charchagan')) return 'Charchoq paytida sokin akustik yoki tabiat tovushlari mos kelishi mumkin.';
      return 'Qaysi kayfiyatdasiz: quvnoq, tinch, diqqat, ruhlantiruvchi yoki charchagan?';
    }

    if (_contains(input, ['ertalabki rejimni yoq', 'uyqu rejimini yoq', 'joylashuv rejimini yoq', 'batareya rejimini yoq', 'bildirishnoma rejimini yoq'])) {
      final key = input.contains('ertalab') ? 'morning' : input.contains('uyqu') ? 'sleep' : input.contains('joylashuv') ? 'location' : input.contains('batareya') ? 'battery' : 'notifications';
      return _setAutomationPreference(key, true);
    }
    if (_contains(input, ['ertalabki rejimni o\'chir', 'uyqu rejimini o\'chir', 'joylashuv rejimini o\'chir', 'batareya rejimini o\'chir', 'bildirishnoma rejimini o\'chir'])) {
      final key = input.contains('ertalab') ? 'morning' : input.contains('uyqu') ? 'sleep' : input.contains('joylashuv') ? 'location' : input.contains('batareya') ? 'battery' : 'notifications';
      return _setAutomationPreference(key, false);
    }

    return null;
  }

  bool _contains(String input, List<String> phrases) => phrases.any(input.contains);

  String _extractAfter(String input, List<String> triggers) {
    for (final trigger in triggers) {
      final index = input.indexOf(trigger);
      if (index >= 0) return input.substring(index + trigger.length).replaceFirst(RegExp(r'^[ :,-]+'), '').trim();
    }
    return '';
  }

  String _extractObject(String input) {
    for (final phrase in ['kalit qayerda', 'qayerga qo\'ydim', 'qayerga qoydim', 'qayerda qoldirdim', 'qayerga joyladim']) {
      if (input.contains(phrase)) {
        final prefix = input.substring(0, input.indexOf(phrase)).replaceAll('eres', '').trim();
        if (prefix.isNotEmpty) return prefix;
        if (phrase == 'kalit qayerda') return 'kalit';
      }
    }
    return '';
  }

  Future<String> _saveMemory(String note) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_memoryKey) ?? '[]';
    List<dynamic> items;
    try { items = List<dynamic>.from(jsonDecode(raw)); }
    catch (_) { items = []; }
    items.insert(0, {'note': note, 'createdAt': DateTime.now().toIso8601String()});
    if (items.length > 100) items = items.take(100).toList();
    await prefs.setString(_memoryKey, _encode(items));
    return 'Eslab qoldim: $note';
  }

  dynamic _decode(String raw) {
    // Kept local to avoid introducing a backend dependency.
    return jsonDecode(raw);
  }

  String _encode(Object value) => jsonEncode(value);

  Future<String> _findMemory(String query) async {
    final prefs = await SharedPreferences.getInstance();
    List<dynamic> items;
    try { items = List<dynamic>.from(_decode(prefs.getString(_memoryKey) ?? '[]')); }
    catch (_) { items = []; }
    final terms = query.isEmpty ? <String>[] : query.split(' ').where((e) => e.length > 2).toList();
    final matches = items.where((item) {
      if (item is! Map || item['note'] is! String) return false;
      final note = normalize(item['note'] as String);
      return terms.isEmpty || terms.any(note.contains);
    }).take(5).toList();
    if (matches.isEmpty) return 'Bu haqda saqlangan eslatma topilmadi. Avval “ERES, eslab qol: ...” deb ayting.';
    return 'Xotiradan topdim:\n${matches.map((item) => '• ${item['note']}').join('\n')}';
  }

  Future<String> _setAutomationPreference(String key, bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> settings = {};
    try { settings = Map<String, dynamic>.from(_decode(prefs.getString(_automationKey) ?? '{}')); } catch (_) {}
    final modes = Map<String, dynamic>.from(settings['modes'] is Map ? settings['modes'] as Map : {});
    modes[key] = enabled;
    settings['modes'] = modes;
    settings['enabled'] = settings['enabled'] != false;
    await prefs.setString(_automationKey, _encode(settings));
    final names = {'morning':'ertalabki','sleep':'uyqu','location':'joylashuv','battery':'batareya','notifications':'bildirishnoma'};
    return '${names[key]} rejimi sozlamasi ${enabled ? 'yoqildi' : 'o‘chirildi'}. Eslatma: tegishli Android hodisa integratsiyasi hali ulanmagan bo‘lsa, bu faqat sozlama hisoblanadi.';
  }

  Future<void> _cancelFocusNotification() async {\n    try {\n      await LocalReminderService.instance.cancel(_focusNotificationId);\n    } catch (_) {\n      // The command remains safe when notifications are unavailable in tests or on-device.\n    }\n  }\n\n  Future<void> _stopAll() async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> settings = {};
    try { settings = Map<String, dynamic>.from(_decode(prefs.getString(_automationKey) ?? '{}')); } catch (_) {}
    settings['enabled'] = false;
    settings['modes'] = <String, bool>{'morning':false,'sleep':false,'location':false,'battery':false,'notifications':false};
    await prefs.setString(_automationKey, _encode(settings));
  }
}
