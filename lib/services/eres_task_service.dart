import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class EresTask {
  const EresTask({required this.id, required this.title, required this.done, required this.createdAt});

  final String id;
  final String title;
  final bool done;
  final int createdAt;

  EresTask copyWith({bool? done}) => EresTask(
    id: id,
    title: title,
    done: done ?? this.done,
    createdAt: createdAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'done': done,
    'createdAt': createdAt,
  };

  factory EresTask.fromJson(Map value) => EresTask(
    id: value['id']?.toString() ?? '',
    title: value['title']?.toString() ?? '',
    done: value['done'] == true,
    createdAt: value['createdAt'] is int ? value['createdAt'] as int : 0,
  );
}

class EresTaskService {
  static const _key = 'eres.tasks.v1';

  Future<List<EresTask>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final data = jsonDecode(raw);
      if (data is! List) return [];
      return data.whereType<Map>().map(EresTask.fromJson)
          .where((task) => task.id.isNotEmpty && task.title.trim().isNotEmpty)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } on FormatException {
      return [];
    }
  }

  Future<EresTask> add(String title) async {
    final clean = title.trim();
    if (clean.isEmpty) throw ArgumentError('Vazifa nomi bo‘sh bo‘lmasligi kerak.');
    final tasks = await load();
    final task = EresTask(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: clean,
      done: false,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    tasks.insert(0, task);
    await _save(tasks);
    return task;
  }

  Future<void> setDone(String id, bool done) async {
    final tasks = await load();
    await _save(tasks.map((task) => task.id == id ? task.copyWith(done: done) : task).toList());
  }

  Future<void> delete(String id) async {
    final tasks = await load();
    await _save(tasks.where((task) => task.id != id).toList());
  }

  Future<void> _save(List<EresTask> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(tasks.map((task) => task.toJson()).toList()));
  }
}
