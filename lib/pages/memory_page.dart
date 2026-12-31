import 'package:flutter/material.dart';

import '../services/eres_memory_service.dart';

class MemoryPage extends StatefulWidget {
  const MemoryPage({super.key, required this.service});
  final EresMemoryService service;

  @override
  State<MemoryPage> createState() => _MemoryPageState();
}

class _MemoryPageState extends State<MemoryPage> {
  List<Map<String, String>> messages = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await widget.service.load();
    if (!mounted) return;
    setState(() { messages = items; loading = false; });
  }

  Future<void> _clear() async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mahalliy xotirani tozalash?'),
        content: const Text('Saqlangan suhbatlar ushbu qurilmadan o‘chiriladi. Bu amalni qaytarib bo‘lmaydi.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Bekor qilish')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Tozalash')),
        ],
      ),
    );
    if (accepted != true) return;
    await widget.service.clear();
    if (!mounted) return;
    setState(() => messages = []);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Mahalliy xotira'),
          actions: [
            IconButton(
              tooltip: 'Xotirani tozalash',
              onPressed: messages.isEmpty ? null : _clear,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : messages.isEmpty
                ? const Center(child: Text('Hozircha saqlangan suhbat yo‘q.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final item = messages[index];
                      final user = item['role'] == 'user';
                      return Card(
                        child: ListTile(
                          leading: Icon(user ? Icons.person_outline : Icons.auto_awesome),
                          title: Text(user ? 'Siz' : 'ERES'),
                          subtitle: Text(item['text'] ?? ''),
                        ),
                      );
                    },
                  ),
      );
}
