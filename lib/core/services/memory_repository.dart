import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A user-owned note stored locally on this device.
class MemoryEntry {
  const MemoryEntry({
    required this.id,
    required this.title,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String note;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  static MemoryEntry? tryParse(Object? value) {
    if (value is! Map) return null;
    final id = value['id']?.toString().trim() ?? '';
    final title = value['title']?.toString().trim() ?? '';
    final note = value['note']?.toString() ?? '';
    final createdAt = DateTime.tryParse(value['createdAt']?.toString() ?? '');
    if (id.isEmpty || title.isEmpty || createdAt == null) return null;
    return MemoryEntry(
      id: id,
      title: title,
      note: note,
      createdAt: createdAt,
    );
  }
}

/// Local persistence boundary for the Memory Timeline.
class MemoryRepository {
  MemoryRepository({SharedPreferences? preferences})
      : _preferences = preferences;

  static const storageKey = 'eres_memory_timeline_v1';

  final SharedPreferences? _preferences;

  Future<SharedPreferences> get _store async =>
      _preferences ?? await SharedPreferences.getInstance();

  Future<List<MemoryEntry>> load() async {
    final raw = (await _store).getString(storageKey);
    if (raw == null || raw.isEmpty) return <MemoryEntry>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <MemoryEntry>[];
      final entries = decoded
          .map(MemoryEntry.tryParse)
          .whereType<MemoryEntry>()
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return entries;
    } on FormatException {
      // Preserve the damaged value for diagnosis/recovery; do not crash the UI.
      return <MemoryEntry>[];
    }
  }

  Future<void> add(MemoryEntry entry) async {
    final entries = await load();
    if (entries.any((item) => item.id == entry.id)) {
      throw StateError('Memory entry ID already exists.');
    }
    entries.add(entry);
    await _write(entries);
  }

  Future<void> delete(String id) async {
    final entries = await load();
    entries.removeWhere((item) => item.id == id);
    await _write(entries);
  }

  Future<void> _write(List<MemoryEntry> entries) async {
    final ok = await (await _store).setString(
      storageKey,
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
    if (!ok) throw StateError('Memory could not be saved to local storage.');
  }
}
