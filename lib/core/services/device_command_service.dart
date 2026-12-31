import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'local_reminder_service.dart';

/// Runs Android actions locally. These commands do not require an AI API key.
class DeviceCommandService {
  static const MethodChannel _channel = MethodChannel('eres/device_actions');

  static Future<void> openPackage(String packageName) async {
    await _channel.invokeMethod<bool>('openApp', {'packageName': packageName});
  }

  static const Map<String, String> _apps = {
    'telegram': 'org.telegram.messenger',
    'youtube': 'com.google.android.youtube',
    'yt': 'com.google.android.youtube',
    'chrome': 'com.android.chrome',
    'xarita': 'com.google.android.apps.maps',
    'maps': 'com.google.android.apps.maps',
    'sozlamalar': 'com.android.settings',
    'settings': 'com.android.settings',
    'kalkulyator': 'com.google.android.calculator',
    'calculator': 'com.google.android.calculator',
    'kamera': 'com.android.camera',
    'camera': 'com.android.camera',
    'gmail': 'com.google.android.gm',
    'play market': 'com.android.vending',
  };

  Future<String?> handle(BuildContext context, String rawText) async {
    final text = rawText.trim();
    final lower = text.toLowerCase();

    if (_containsAny(lower, ['eslatma', 'taqvimga', 'calendar event', 'reja tuz'])) {
      return _createReminder(context, text);
    }
    if (_containsAny(lower, ['budilnik', 'alarm', 'uyg‘ot', 'uygot'])) {
      return _setAlarm(context, text);
    }
    if (_containsAny(lower, ['qidir', 'izla', 'google dan', 'internetdan'])) {
      final query = _extractSearchQuery(text);
      if (query.isEmpty) {
        return 'Nimani qidirishim kerak? Masalan: “Toshkent ob-havosini qidir”.';
      }
      await _channel.invokeMethod<bool>('searchWeb', {'query': query});
      return '“$query” bo‘yicha qidiruv ochildi.';
    }
    if (_containsAny(lower, ['ochib ber', 'och ', 'ishga tushir', 'oching'])) {
      final app = _findApp(lower);
      if (app == null) {
        return 'Qaysi ilovani ochay? Hozircha Telegram, YouTube, Chrome, Maps, Sozlamalar, Kalkulyator va Gmail qo‘llab-quvvatlanadi.';
      }
      await _channel.invokeMethod<bool>('openApp', {'packageName': app.value});
      return '${app.key} ochildi.';
    }
    if (_containsAny(lower, ['qo‘ng‘iroq qil', 'qongiroq qil', 'tel qil', 'telefon qil', 'raqamga qo‘ng‘iroq'])) {
      return _dial(context, text);
    }
    if (_containsAny(lower, ['xabar yubor', 'sms yubor', 'deb yubor', 'yozib yubor'])) {
      return _composeSms(context, text);
    }
    return null;
  }

  bool _containsAny(String text, List<String> terms) =>
      terms.any((term) => text.contains(term));

  String _extractSearchQuery(String text) {
    var query = text.trim();
    query = query.replaceFirst(
      RegExp(r'^(internetdan|google dan|google orqali|qidirib ber|qidir|izla)\s*', caseSensitive: false),
      '',
    );
    query = query.replaceFirst(
      RegExp(r'\s*(ni|haqida)?\s*(qidirib ber|qidir|izla)$', caseSensitive: false),
      '',
    );
    query = query.replaceFirst(RegExp(r'\s*internetdan qidir$', caseSensitive: false), '');
    return query.trim().replaceAll(RegExp(r'^[“"]|[”"]$'), '');
  }

  MapEntry<String, String>? _findApp(String text) {
    for (final app in _apps.entries) {
      if (text.contains(app.key)) return app;
    }
    return null;
  }

  Future<String> _setAlarm(BuildContext context, String text) async {
    final match = RegExp(r'(\d{1,2})(?:[:.](\d{2}))?').firstMatch(text);
    int? hour = match == null ? null : int.tryParse(match.group(1)!);
    int minute = match?.group(2) == null ? 0 : int.tryParse(match!.group(2)!) ?? 0;
    if (hour == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      final selected = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        helpText: 'Budilnik vaqtini tanlang',
      );
      if (selected == null) return 'Budilnik qo‘yish bekor qilindi.';
      hour = selected.hour;
      minute = selected.minute;
    }
    await _channel.invokeMethod<bool>('setAlarm', {
      'hour': hour,
      'minute': minute,
      'label': 'ERES budilnik',
    });
    return 'Soat ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} uchun Clock budilnik oynasi ochildi. Saqlashni Clock ilovasida tasdiqlang.';
  }

  Future<String?> _pickContactNumber(BuildContext context) async {
    final nameController = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kontaktni topish'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Kontakt ismi'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, nameController.text.trim()),
            child: const Text('Qidirish'),
          ),
        ],
      ),
    );
    nameController.dispose();
    if (name == null || name.trim().isEmpty) return null;

    final permission = await Permission.contacts.request();
    if (!permission.isGranted) return null;

    final contacts = await _channel.invokeMethod<List<dynamic>>(
          'findContacts',
          {'query': name.trim()},
        ) ??
        [];
    if (contacts.isEmpty || !context.mounted) return null;

    if (contacts.length == 1) {
      final contact = Map<String, dynamic>.from(contacts.first as Map);
      return contact['number']?.toString();
    }

    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kontaktni tanlang'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: contacts.map((item) {
              final contact = Map<String, dynamic>.from(item as Map);
              final display = contact['name']?.toString() ?? 'Nomsiz';
              final number = contact['number']?.toString() ?? '';
              return ListTile(
                title: Text(display),
                subtitle: Text(number),
                onTap: () => Navigator.pop(dialogContext, number),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Future<String> _createReminder(BuildContext context, String text) async {
    var title = text
        .replaceFirst(
          RegExp(r'^(eslatma|taqvimga|calendar event|reja tuz)\s*', caseSensitive: false),
          '',
        )
        .trim();
    if (title.isEmpty) title = 'ERES eslatmasi';

    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
      helpText: 'Eslatma sanasini tanlang',
    );
    if (date == null) return 'Eslatma yaratish bekor qilindi.';
    if (!context.mounted) return 'Eslatma oynasi yopildi.';

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10))),
      helpText: 'Eslatma vaqtini tanlang',
    );
    if (time == null) return 'Eslatma yaratish bekor qilindi.';

    final start = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (!start.isAfter(DateTime.now())) {
      return 'Eslatma vaqti o‘tib ketgan. Kelajakdagi vaqtni tanlang.';
    }
    final id = start.millisecondsSinceEpoch.remainder(2147483647);
    await LocalReminderService.instance.schedule(
      id: id,
      title: title,
      body: 'ERES eslatmasi',
      scheduledAt: start,
    );
    return '“$title” eslatmasi qurilmaga saqlandi. Belgilangan vaqtda ERES bildirishnoma chiqaradi.';
  }

  Future<String> _dial(BuildContext context, String text) async {
    final numberMatch = RegExp(r'(\+?\d[\d\s()\-]{5,}\d)').firstMatch(text);
    final contactNumber = numberMatch == null ? await _pickContactNumber(context) : null;
    final controller = TextEditingController(
      text: numberMatch?.group(1)?.trim() ?? contactNumber ?? '',
    );
    if (!context.mounted) {
      controller.dispose();
      return 'Oyna yopildi. Qo‘ng‘iroq bekor qilindi.';
    }
    final number = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Qo‘ng‘iroq qilish'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.phone,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Telefon raqami'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Dialer ochish'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (number == null || number.isEmpty) return 'Qo‘ng‘iroq bekor qilindi.';
    await _channel.invokeMethod<bool>('dial', {'number': number});
    return 'Telefon raqami Dialer’da ochildi. Qo‘ng‘iroqni o‘zingiz tasdiqlaysiz.';
  }

  Future<String> _composeSms(BuildContext context, String text) async {
    final numberMatch = RegExp(r'(\+?\d[\d\s()\-]{5,}\d)').firstMatch(text);
    final contactNumber = numberMatch == null ? await _pickContactNumber(context) : null;
    final bodyMatch = RegExp(r'(.+?)\s+deb yubor', caseSensitive: false).firstMatch(text);
    final numberController = TextEditingController(
      text: numberMatch?.group(1)?.trim() ?? contactNumber ?? '',
    );
    final bodyController = TextEditingController(text: bodyMatch?.group(1)?.trim() ?? '');
    if (!context.mounted) {
      numberController.dispose();
      bodyController.dispose();
      return 'SMS tayyorlash bekor qilindi.';
    }

    final details = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('SMS tayyorlash'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: numberController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Qabul qiluvchi raqami'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bodyController,
                minLines: 2,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Xabar matni'),
              ),
              const SizedBox(height: 8),
              const Text(
                'ERES xabarni yubormaydi — SMS ilovasini ochadi. Yuborishni o‘zingiz tasdiqlaysiz.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Bekor qilish'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, {
              'number': numberController.text.trim(),
              'body': bodyController.text.trim(),
            }),
            child: const Text('SMS ilovasini ochish'),
          ),
        ],
      ),
    );
    numberController.dispose();
    bodyController.dispose();

    if (details == null || details['number']!.isEmpty || details['body']!.isEmpty) {
      return 'SMS tayyorlash bekor qilindi yoki ma’lumot yetarli emas.';
    }
    await _channel.invokeMethod<bool>('composeSms', details);
    return 'SMS ilovasi tayyor xabar bilan ochildi. Yuborishdan oldin matn va raqamni tekshiring.';
  }
}
