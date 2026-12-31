import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/eres_colors.dart';

class AutomationHubPage extends StatefulWidget {
  const AutomationHubPage({super.key});

  @override
  State<AutomationHubPage> createState() => _AutomationHubPageState();
}

class _AutomationHubPageState extends State<AutomationHubPage> {
  static const _settingsKey = 'eres_automation_settings_v1';
  static const _historyKey = 'eres_automation_history_v1';
  static const _routinesKey = 'eres_saved_routines_v1';

  static const _defaults = <String, bool>{
    'morning': false,
    'sleep': false,
    'location': false,
    'battery': true,
    'notifications': false,
  };

  final Map<String, bool> _modes = Map<String, bool>.from(_defaults);
  final List<Map<String, dynamic>> _history = [];
  final List<Map<String, dynamic>> _routines = [];
  bool _loading = true;
  bool _enabled = true;
  String _personality = 'Jiddiy';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final settings = jsonDecode(prefs.getString(_settingsKey) ?? '{}');
      if (settings is Map) {
        _enabled = settings['enabled'] != false;
        _personality = settings['personality'] == 'Hazilkash' ? 'Hazilkash' : 'Jiddiy';
        final modes = settings['modes'];
        if (modes is Map) {
          for (final key in _defaults.keys) {
            _modes[key] = modes[key] == true;
          }
        }
      }
      _readList(prefs.getString(_historyKey), _history);
      _readList(prefs.getString(_routinesKey), _routines);
    } catch (_) {
      // Keep safe defaults if a stored record is malformed.
    }
    if (mounted) setState(() => _loading = false);
  }

  void _readList(String? raw, List<Map<String, dynamic>> target) {
    if (raw == null) return;
    final value = jsonDecode(raw);
    if (value is List) {
      for (final item in value) {
        if (item is Map) target.add(Map<String, dynamic>.from(item));
      }
    }
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode({
      'enabled': _enabled,
      'personality': _personality,
      'modes': _modes,
    }));
  }

  Future<void> _record(String title, String detail) async {
    _history.insert(0, {
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'title': title,
      'detail': detail,
      'at': DateTime.now().toIso8601String(),
    });
    if (_history.length > 100) _history.removeRange(100, _history.length);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_historyKey, jsonEncode(_history));
    if (mounted) setState(() {});
  }

  String _title(String key) => switch (key) {
    'morning' => 'Ertalabki hisobot',
    'sleep' => 'Uyqu rejimi',
    'location' => 'Joylashuv eslatmalari',
    'battery' => 'Batareya qo‘riqchisi',
    'notifications' => 'Bildirishnoma saralash',
    _ => key,
  };

  String _description(String key) => switch (key) {
    'morning' => 'Kun rejasi va ma’lumotlar hisoboti sozlamasi.',
    'sleep' => 'Uyqu vaqti uchun tinch rejim sozlamasi.',
    'location' => 'Saqlangan joylar bo‘yicha eslatmalar sozlamasi.',
    'battery' => 'Quvvat holati haqida ogohlantirish sozlamasi.',
    'notifications' => 'Bildirishnomalarni muhimligiga ko‘ra saralash sozlamasi.',
    _ => '',
  };

  IconData _icon(String key) => switch (key) {
    'morning' => Icons.wb_twilight_rounded,
    'sleep' => Icons.nightlight_round,
    'location' => Icons.location_on_outlined,
    'battery' => Icons.battery_charging_full_rounded,
    'notifications' => Icons.notifications_active_outlined,
    _ => Icons.auto_awesome,
  };

  Future<void> _setMode(String key, bool value) async {
    if (!_enabled && value) return;
    setState(() => _modes[key] = value);
    await _saveSettings();
    await _record(value ? '${_title(key)} yoqildi' : '${_title(key)} o‘chirildi',
        'Rejim sozlamasi foydalanuvchi tomonidan o‘zgartirildi.');
  }

  Future<void> _stopAll() async {
    setState(() {
      _enabled = false;
      for (final key in _modes.keys) {
        _modes[key] = false;
      }
    });
    await _saveSettings();
    await _record('ERES to‘xta', 'Barcha avtomatik rejimlar o‘chirildi.');
  }

  Future<void> _resume() async {
    setState(() => _enabled = true);
    await _saveSettings();
    await _record('Avtomatika qayta yoqildi', 'Rejimlarni alohida yoqishingiz mumkin.');
  }

  Future<void> _addRoutine() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Yangi tezkor rejim'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 40,
          decoration: const InputDecoration(labelText: 'Rejim nomi', hintText: 'Masalan: Ish rejimi'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Bekor qilish')),
          FilledButton(onPressed: () => Navigator.pop(c, controller.text.trim()), child: const Text('Saqlash')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    _routines.insert(0, {
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'name': name,
      'createdAt': DateTime.now().toIso8601String(),
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_routinesKey, jsonEncode(_routines));
    await _record('“$name” rejimi saqlandi', 'Tezkor rejim nomi yaratildi.');
  }

  Future<void> _runRoutine(Map<String, dynamic> routine) async {
    if (!_enabled) {
      _toast('Avval avtomatik boshqaruvni qayta yoqing.');
      return;
    }
    final name = routine['name']?.toString() ?? 'Tezkor rejim';
    await _record('“$name” tanlandi', 'Saqlangan rejim ishga tushirish uchun tanlandi.');
    _toast('“$name” uchun amallar keyingi integratsiya bosqichida ulanadi.');
  }

  Future<void> _clearHistory() async {
    setState(() => _history.clear());
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_historyKey, '[]');
  }

  void _toast(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _heading(String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1)),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(color: EresColors.mutedGray, fontSize: 11)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      backgroundColor: EresColors.obsidianBlack,
      appBar: AppBar(title: const Text('Smart Automation'), backgroundColor: EresColors.obsidianBlack),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          _masterCard(),
          const SizedBox(height: 20),
          _heading('AVTOMATIK REJIMLAR', 'Har bir rejimni alohida boshqaring'),
          const SizedBox(height: 10),
          ..._defaults.keys.map(_modeTile),
          const SizedBox(height: 20),
          _heading('JARVIS USLUBI', 'ERES muloqot xarakteri'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: _decoration(),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Jiddiy', label: Text('Jiddiy'), icon: Icon(Icons.business_center_outlined)),
                ButtonSegment(value: 'Hazilkash', label: Text('Hazilkash'), icon: Icon(Icons.sentiment_satisfied_alt)),
              ],
              selected: {_personality},
              onSelectionChanged: (values) async {
                setState(() => _personality = values.first);
                await _saveSettings();
                await _record('Muloqot uslubi o‘zgardi', _personality);
              },
            ),
          ),
          const SizedBox(height: 20),
          _heading('SAQLANGAN REJIMLAR', 'Tezkor buyruqlarga nom bering'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: _decoration(),
            child: Column(children: [
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(onPressed: _addRoutine, icon: const Icon(Icons.add), label: const Text('Yangi rejim nomini saqlash')),
              ),
              if (_routines.isEmpty)
                const Padding(padding: EdgeInsets.all(12), child: Text('Hali saqlangan rejim yo‘q.', style: TextStyle(color: EresColors.mutedGray))),
              ..._routines.map((routine) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.bolt_rounded, color: EresColors.electricViolet),
                title: Text(routine['name']?.toString() ?? 'Rejim'),
                trailing: IconButton(onPressed: () => _runRoutine(routine), icon: const Icon(Icons.play_arrow_rounded)),
              )),
            ]),
          ),
          const SizedBox(height: 20),
          _heading('AMALLAR TARIXI', 'Oxirgi 100 ta sozlama yozuvi'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: _decoration(),
            child: Column(children: [
              Row(children: [
                const Expanded(child: Text('Faoliyat tarixi', style: TextStyle(fontWeight: FontWeight.w700))),
                TextButton(onPressed: _history.isEmpty ? null : _clearHistory, child: const Text('Tozalash')),
              ]),
              if (_history.isEmpty)
                const Padding(padding: EdgeInsets.all(12), child: Text('Hozircha tarix bo‘sh.', style: TextStyle(color: EresColors.mutedGray))),
              ..._history.take(12).map((entry) {
                final at = DateTime.tryParse(entry['at']?.toString() ?? '');
                final stamp = at == null ? '' : at.toString().substring(0, 16);
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history_rounded, size: 19, color: EresColors.mutedGray),
                  title: Text(entry['title']?.toString() ?? 'Amal', style: const TextStyle(fontSize: 12)),
                  subtitle: Text(stamp, style: const TextStyle(fontSize: 10, color: EresColors.mutedGray)),
                );
              }),
            ]),
          ),
          const SizedBox(height: 14),
          const Text(
            'Xavfsizlik: to‘lov va ma’lumotlarni o‘chirish avtomatik rejimlarda taqiqlanadi. Xabar yuborish va boshqa tashqi amallar alohida tasdiq talab qiladi.',
            style: TextStyle(color: EresColors.mutedGray, fontSize: 11, height: 1.5),
          ),
        ],
      ),
    );
  }

  BoxDecoration _decoration() => BoxDecoration(
    color: EresColors.charcoalSurface,
    borderRadius: BorderRadius.circular(17),
    border: Border.all(color: EresColors.slateBorder),
  );

  Widget _masterCard() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: EresColors.charcoalSurface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _enabled ? EresColors.electricViolet : EresColors.slateBorder),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.shield_rounded, color: EresColors.electricViolet),
        const SizedBox(width: 8),
        const Expanded(child: Text('Avtomatik boshqaruv', style: TextStyle(fontWeight: FontWeight.w800))),
        Switch.adaptive(value: _enabled, onChanged: (value) => value ? _resume() : _stopAll()),
      ]),
      Text(_enabled ? 'Avtomatika ruxsat etilgan.' : 'Barcha avtomatik rejimlar to‘xtatilgan.',
          style: const TextStyle(color: EresColors.mutedGray, fontSize: 12)),
      const SizedBox(height: 10),
      SizedBox(width: double.infinity, child: OutlinedButton.icon(
        onPressed: _enabled ? _stopAll : null,
        icon: const Icon(Icons.stop_circle_outlined),
        label: const Text('ERES, TO‘XTA'),
      )),
    ]),
  );

  Widget _modeTile(String key) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: _decoration(),
    child: SwitchListTile.adaptive(
      value: _modes[key] ?? false,
      onChanged: _enabled ? (value) => _setMode(key, value) : null,
      secondary: Icon(_icon(key), color: EresColors.electricViolet),
      title: Text(_title(key), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      subtitle: Text(_description(key), style: const TextStyle(color: EresColors.mutedGray, fontSize: 11)),
    ),
  );
}
