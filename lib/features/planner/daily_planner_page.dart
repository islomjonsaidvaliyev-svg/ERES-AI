import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _PlannerTask {
  const _PlannerTask({required this.id, required this.title, required this.done, required this.createdAt});
  final String id;
  final String title;
  final bool done;
  final DateTime createdAt;
  Map<String, Object?> toJson() => {'id': id, 'title': title, 'done': done, 'createdAt': createdAt.toIso8601String()};
  factory _PlannerTask.fromJson(Map<String, dynamic> json) => _PlannerTask(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    done: json['done'] == true,
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
  );
  _PlannerTask copyWith({bool? done}) => _PlannerTask(id: id, title: title, done: done ?? this.done, createdAt: createdAt);
}

class DailyPlannerPage extends StatefulWidget {
  const DailyPlannerPage({super.key});
  @override
  State<DailyPlannerPage> createState() => _DailyPlannerPageState();
}

class _DailyPlannerPageState extends State<DailyPlannerPage> {
  static const _plannerPrefsKey = 'eres_daily_planner_v1';
  final List<_PlannerTask> _tasks = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _loadTasks(); }

  Future<void> _loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_plannerPrefsKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _tasks.addAll(decoded.whereType<Map>().map((item) => _PlannerTask.fromJson(Map<String, dynamic>.from(item))));
        }
      }
      _tasks.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    } catch (_) {
      // Recover gracefully if a local preference was damaged.
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_plannerPrefsKey, jsonEncode(_tasks.map((task) => task.toJson()).toList()));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vazifalarni saqlashda xatolik yuz berdi.')));
    }
  }

  Future<void> _addTask() async {
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Yangi vazifa'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 90,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Masalan, darslarni takrorlash', labelText: 'Vazifa nomi'),
          onSubmitted: (_) => Navigator.of(dialogContext).pop(controller.text.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Bekor qilish')),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()), child: const Text('Qo‘shish')),
        ],
      ),
    );
    controller.dispose();
    if (title == null || title.trim().isEmpty) return;
    setState(() {
      _tasks.add(_PlannerTask(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.trim(),
        done: false,
        createdAt: DateTime.now(),
      ));
    });
    await _persist();
  }

  Future<void> _toggleTask(_PlannerTask task, bool value) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index < 0) return;
    setState(() => _tasks[index] = task.copyWith(done: value));
    await _persist();
  }

  Future<void> _deleteTask(_PlannerTask task) async {
    setState(() => _tasks.removeWhere((item) => item.id == task.id));
    await _persist();
  }

  @override
  Widget build(BuildContext context) {
    final completed = _tasks.where((task) => task.done).length;
    final progress = _tasks.isEmpty ? 0.0 : completed / _tasks.length;
    final now = DateTime.now();
    const months = ['Yanvar','Fevral','Mart','Aprel','May','Iyun','Iyul','Avgust','Sentabr','Oktabr','Noyabr','Dekabr'];
    return Scaffold(
      backgroundColor: const Color(0xFFF3F8FC),
      appBar: AppBar(backgroundColor: const Color(0xFFF3F8FC), title: const Text('Daily Planner', style: TextStyle(fontWeight: FontWeight.w800))),
      floatingActionButton: FloatingActionButton.extended(onPressed: _addTask, icon: const Icon(Icons.add_rounded), label: const Text('Vazifa qo‘shish')),
      body: _loading ? const Center(child: CircularProgressIndicator()) : ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFE3F2FF), Color(0xFFEDEBFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(now.day.toString() + ' ' + months[now.month - 1] + ' ' + now.year.toString(), style: const TextStyle(color: Color(0xFF557797), fontWeight: FontWeight.w700)),
              const SizedBox(height: 9),
              const Text('Bugungi rejangiz', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: Color(0xFF172B3A))),
              const SizedBox(height: 17),
              Row(children: [
                Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(minHeight: 9, value: progress, backgroundColor: Colors.white, color: const Color(0xFF4E9BCB)))),
                const SizedBox(width: 12),
                Text(completed.toString() + '/' + _tasks.length.toString(), style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF345A91))),
              ]),
              const SizedBox(height: 7),
              Text(_tasks.isEmpty ? 'Rejangizni tuzish uchun birinchi vazifani qo‘shing.' : completed == _tasks.length ? 'Ajoyib! Barcha vazifalar bajarildi.' : 'Har bir kichik qadam — oldinga siljish.', style: const TextStyle(color: Color(0xFF637F96), fontSize: 12)),
            ]),
          ),
          const SizedBox(height: 22),
          Row(children: [
            const Expanded(child: Text('VAZIFALAR', style: TextStyle(color: Color(0xFF526C82), fontSize: 12, letterSpacing: 1.3, fontWeight: FontWeight.w900))),
            Text((_tasks.length - completed).toString() + ' ta qoldi', style: const TextStyle(color: Color(0xFF7C91A2), fontSize: 11)),
          ]),
          const SizedBox(height: 10),
          if (_tasks.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: const Column(children: [
                Icon(Icons.event_note_rounded, size: 42, color: Color(0xFF82B5D5)),
                SizedBox(height: 10),
                Text('Hozircha vazifa yo‘q', style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(height: 5),
                Text('Pastdagi tugma orqali kunlik rejangizni yarating.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF7C91A2), fontSize: 12)),
              ]),
            )
          else
            ..._tasks.map((task) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: task.done ? const Color(0xFFD7EEE5) : const Color(0xFFE5EEF4)),
                ),
                child: ListTile(
                  leading: Checkbox.adaptive(value: task.done, activeColor: const Color(0xFF48A985), onChanged: (value) => _toggleTask(task, value ?? false)),
                  title: Text(task.title, style: TextStyle(fontWeight: FontWeight.w700, decoration: task.done ? TextDecoration.lineThrough : TextDecoration.none, color: task.done ? const Color(0xFF91A2AE) : const Color(0xFF172B3A))),
                  subtitle: Text(task.done ? 'Bajarildi' : 'Bajarilishi kutilmoqda', style: const TextStyle(color: Color(0xFF8A9BA8), fontSize: 11)),
                  trailing: IconButton(tooltip: 'O‘chirish', onPressed: () => _deleteTask(task), icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFF9AAAB5))),
                ),
              ),
            )),
        ],
      ),
    );
  }
}
