import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/eres_colors.dart';

class _Memory {
  const _Memory({required this.id, required this.title, required this.note, required this.createdAt});
  final String id;
  final String title;
  final String note;
  final DateTime createdAt;
  Map<String, Object?> toJson() => {'id': id, 'title': title, 'note': note, 'createdAt': createdAt.toIso8601String()};
  factory _Memory.fromJson(Map<String, dynamic> json) => _Memory(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    note: json['note']?.toString() ?? '',
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
  );
}

class MemoryPage extends StatefulWidget {
  const MemoryPage({super.key});
  @override
  State<MemoryPage> createState() => _MemoryPageState();
}

class _MemoryPageState extends State<MemoryPage> {
  static const _key = 'eres_memory_timeline_v1';
  final List<_Memory> _items = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        _items.addAll(list.whereType<Map<String, dynamic>>().map(_Memory.fromJson));
      } catch (_) { /* Ignore damaged local data; user can start a clean timeline. */ }
    }
    _items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_items.map((item) => item.toJson()).toList()));
  }

  Future<void> _addMemory() async {
    final title = TextEditingController();
    final note = TextEditingController();
    final value = await showDialog<({String title, String note})>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Yangi xotira'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: title, autofocus: true, decoration: const InputDecoration(labelText: 'Sarlavha')),
          TextField(controller: note, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Tafsilotlar')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Bekor qilish')),
          FilledButton(onPressed: () => Navigator.pop(ctx, (title: title.text.trim(), note: note.text.trim())), child: const Text('Saqlash')),
        ],
      ),
    );
    title.dispose(); note.dispose();
    if (value == null || value.title.isEmpty) return;
    final item = _Memory(id: DateTime.now().microsecondsSinceEpoch.toString(), title: value.title, note: value.note, createdAt: DateTime.now());
    setState(() { _items.insert(0, item); });
    await _save();
  }

  Future<void> _delete(_Memory item) async {
    setState(() => _items.removeWhere((entry) => entry.id == item.id));
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EresColors.obsidianBlack,
      body: SafeArea(child: _loading ? const Center(child: CircularProgressIndicator()) : ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
        children: [
          Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Memory Timeline', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: EresColors.pureWhite)),
              SizedBox(height: 5),
              Text('Muhim ma’lumotlaringiz — o‘z qurilmangizda', style: TextStyle(color: EresColors.mutedGray, fontSize: 12)),
            ])),
            IconButton.filled(onPressed: _addMemory, icon: const Icon(Icons.add_rounded), style: IconButton.styleFrom(backgroundColor: EresColors.electricViolet, foregroundColor: EresColors.pureWhite)),
          ]),
          const SizedBox(height: 20),
          if (_items.isEmpty)
            Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: EresColors.charcoalSurface, borderRadius: BorderRadius.circular(20), border: Border.all(color: EresColors.slateBorder)), child: const Column(children: [
              Icon(Icons.bubble_chart_rounded, size: 42, color: EresColors.electricViolet),
              SizedBox(height: 10),
              Text('Hozircha xotira yo‘q', style: TextStyle(fontWeight: FontWeight.w700, color: EresColors.pureWhite)),
              SizedBox(height: 5),
              Text('Muhim reja yoki eslatmani + tugmasi orqali saqlang.', textAlign: TextAlign.center, style: TextStyle(color: EresColors.mutedGray, fontSize: 12)),
            ]))
          else
            ..._items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AnimatedOpacity(opacity: 1, duration: const Duration(milliseconds: 240), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Column(children: [
                  Container(width: 12, height: 12, decoration: const BoxDecoration(color: EresColors.electricViolet, shape: BoxShape.circle)),
                  Container(width: 2, height: 86, color: EresColors.slateBorder),
                ]),
                const SizedBox(width: 12),
                Expanded(child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(color: EresColors.charcoalSurface, borderRadius: BorderRadius.circular(18), border: Border.all(color: EresColors.slateBorder), boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 16, offset: Offset(0, 6))]),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700, color: EresColors.pureWhite)),
                    if (item.note.isNotEmpty) ...[const SizedBox(height: 5), Text(item.note, style: const TextStyle(color: EresColors.neutralStone, height: 1.4))],
                    const SizedBox(height: 9),
                    Row(children: [
                      Expanded(child: Text('${item.createdAt.day.toString().padLeft(2, '0')}.${item.createdAt.month.toString().padLeft(2, '0')}.${item.createdAt.year}', style: const TextStyle(fontSize: 11, color: EresColors.mutedGray))),
                      IconButton(visualDensity: VisualDensity.compact, onPressed: () => _delete(item), icon: const Icon(Icons.delete_outline_rounded, size: 19, color: EresColors.mutedGray)),
                    ]),
                  ]),
                )),
              ])),
            )),
        ],
      )),
    );
  }
}
