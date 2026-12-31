import 'package:flutter/material.dart';

import '../services/eres_task_service.dart';

class EresTasksPage extends StatefulWidget {
  const EresTasksPage({super.key});

  @override
  State<EresTasksPage> createState() => _EresTasksPageState();
}

class _EresTasksPageState extends State<EresTasksPage> {
  final service = EresTaskService();
  final input = TextEditingController();
  List<EresTask> tasks = [];
  String filter = 'all';
  bool loading = true;
  bool adding = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await service.load();
    if (!mounted) return;
    setState(() { tasks = items; loading = false; });
  }

  Future<void> _add() async {
    if (adding || input.text.trim().isEmpty) return;
    setState(() => adding = true);
    try {
      await service.add(input.text);
      input.clear();
      await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Vazifa qo‘shilmadi: $error')));
    } finally {
      if (mounted) setState(() => adding = false);
    }
  }

  Future<void> _toggle(EresTask task, bool value) async {
    await service.setDone(task.id, value);
    await _load();
  }

  Future<void> _delete(EresTask task) async {
    await service.delete(task.id);
    await _load();
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = tasks.where((task) =>
      filter == 'all' || (filter == 'open' ? !task.done : task.done)).toList();
    final done = tasks.where((task) => task.done).length;
    return Scaffold(
      body: loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            Text('Vazifalar', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${tasks.length - done} ta bajarilishi kerak · $done ta bajarilgan'),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Expanded(child: TextField(
                    controller: input,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _add(),
                    decoration: const InputDecoration(
                      hintText: 'Yangi vazifa…',
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.add_task),
                    ),
                  )),
                  IconButton.filled(
                    tooltip: 'Vazifa qo‘shish',
                    onPressed: adding ? null : _add,
                    icon: adding
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.add),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'all', label: Text('Barchasi')),
                ButtonSegment(value: 'open', label: Text('Faol')),
                ButtonSegment(value: 'done', label: Text('Bajarilgan')),
              ],
              selected: {filter},
              onSelectionChanged: (value) => setState(() => filter = value.first),
            ),
            const SizedBox(height: 12),
            if (visible.isEmpty)
              Card(child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(children: [
                  Icon(filter == 'done' ? Icons.task_alt : Icons.inbox_outlined, size: 42, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 8),
                  Text(tasks.isEmpty ? 'Hozircha vazifalar yo‘q' : 'Bu bo‘lim bo‘sh', style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  const Text('Yuqoridagi maydondan yangi vazifa qo‘shing.', textAlign: TextAlign.center),
                ]),
              ))
            else
              ...visible.map((task) => Card(
                child: CheckboxListTile(
                  value: task.done,
                  onChanged: (value) => _toggle(task, value ?? false),
                  title: Text(task.title, style: TextStyle(
                    decoration: task.done ? TextDecoration.lineThrough : null,
                    color: task.done ? Theme.of(context).colorScheme.onSurfaceVariant : null,
                  )),
                  secondary: IconButton(
                    tooltip: 'Vazifani o‘chirish',
                    onPressed: () => _delete(task),
                    icon: const Icon(Icons.delete_outline),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              )),
          ],
        ),
    );
  }
}
