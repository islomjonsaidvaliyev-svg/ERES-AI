import 'package:flutter/material.dart';

import '../../core/services/memory_repository.dart';
import '../../core/theme/eres_colors.dart';

class MemoryPage extends StatefulWidget {
  const MemoryPage({super.key});

  @override
  State<MemoryPage> createState() => _MemoryPageState();
}

class _MemoryPageState extends State<MemoryPage> {
  final MemoryRepository _repository = MemoryRepository();
  List<MemoryEntry> _items = <MemoryEntry>[];
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final entries = await _repository.load();
      if (!mounted) return;
      setState(() {
        _items = entries;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Xotirani yuklab bo‘lmadi: $error';
      });
    }
  }

  Future<void> _addMemory() async {
    final title = TextEditingController();
    final note = TextEditingController();
    final value = await showDialog<({String title, String note})>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Yangi xotira'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Sarlavha'),
            ),
            TextField(
              controller: note,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Tafsilotlar'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              (title: title.text.trim(), note: note.text.trim()),
            ),
            child: const Text('Saqlash'),
          ),
        ],
      ),
    );
    title.dispose();
    note.dispose();

    if (value == null || value.title.isEmpty || _saving) return;
    final now = DateTime.now();
    final entry = MemoryEntry(
      id: now.microsecondsSinceEpoch.toString(),
      title: value.title,
      note: value.note,
      createdAt: now,
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _repository.add(entry);
      if (!mounted) return;
      setState(() {
        _items = [entry, ..._items]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      });
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Xotirani saqlab bo‘lmadi: $error');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete(MemoryEntry entry) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _repository.delete(entry.id);
      if (!mounted) return;
      setState(() => _items.removeWhere((item) => item.id == entry.id));
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Xotirani o‘chirib bo‘lmadi: $error');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EresColors.obsidianBlack,
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Memory Timeline',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                color: EresColors.pureWhite,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Muhim ma’lumotlaringiz — o‘z qurilmangizda',
                              style: TextStyle(
                                color: EresColors.mutedGray,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filled(
                        onPressed: _saving ? null : _addMemory,
                        icon: const Icon(Icons.add_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: EresColors.electricViolet,
                          foregroundColor: EresColors.pureWhite,
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _error!,
                      style: const TextStyle(color: EresColors.coralRed),
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (_items.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: EresColors.charcoalSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: EresColors.slateBorder),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.bubble_chart_rounded,
                            size: 42,
                            color: EresColors.electricViolet,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Hozircha xotira yo‘q',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: EresColors.pureWhite,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Muhim reja yoki eslatmani + tugmasi orqali saqlang.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: EresColors.mutedGray,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: const BoxDecoration(
                                    color: EresColors.electricViolet,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Container(
                                  width: 2,
                                  height: 86,
                                  color: EresColors.slateBorder,
                                ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: EresColors.charcoalSurface,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: EresColors.slateBorder,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: EresColors.pureWhite,
                                      ),
                                    ),
                                    if (item.note.isNotEmpty) ...[
                                      const SizedBox(height: 5),
                                      Text(
                                        item.note,
                                        style: const TextStyle(
                                          color: EresColors.neutralStone,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 9),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _formatDate(item.createdAt),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: EresColors.mutedGray,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Xotirani o‘chirish',
                                          visualDensity: VisualDensity.compact,
                                          onPressed: _saving
                                              ? null
                                              : () => _delete(item),
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            size: 19,
                                            color: EresColors.mutedGray,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
