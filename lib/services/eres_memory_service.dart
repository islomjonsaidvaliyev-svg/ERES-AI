import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class EresMemoryService {
  static const _key = 'eres.local_conversation_v1';

  Future<List<Map<String, String>>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((item) => {
                'role': item['role']?.toString() ?? '',
                'text': item['text']?.toString() ?? '',
              })
          .where((item) =>
              (item['role'] == 'user' || item['role'] == 'assistant') &&
              item['text']!.isNotEmpty)
          .toList(growable: true);
    } on FormatException {
      return [];
    }
  }

  Future<void> save(List<Map<String, String>> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final safeMessages = messages
        .where((item) =>
            (item['role'] == 'user' || item['role'] == 'assistant') &&
            (item['text'] ?? '').isNotEmpty)
        .toList(growable: false);
    final trimmed = safeMessages.length > 100
        ? safeMessages.sublist(safeMessages.length - 100)
        : safeMessages;
    await prefs.setString(_key, jsonEncode(trimmed));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
