import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pages/brain_settings_page.dart';
import 'pages/memory_page.dart';
import 'pages/tasks_page.dart';
import 'services/eres_ai_service.dart';
import 'services/eres_native_bridge.dart';
import 'services/eres_offline_voice_service.dart';
import 'services/eres_memory_service.dart';
import 'services/eres_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = EresSettings(await SharedPreferences.getInstance());
  runApp(EresApp(settings: settings));
}

class EresApp extends StatefulWidget {
  const EresApp({super.key, required this.settings});
  final EresSettings settings;

  @override
  State<EresApp> createState() => _EresAppState();
}

class _EresAppState extends State<EresApp> {
  late bool dark = widget.settings.darkMode;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'ERES',
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: EresHome(
      settings: widget.settings,
      onThemeChanged: (value) async {
        await widget.settings.setDarkMode(value);
        setState(() => dark = value);
      },
    ),
  );
}

ThemeData _theme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  const blue = Color(0xFF69B7FF);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: blue,
      brightness: brightness,
      surface: isDark ? const Color(0xFF121D29) : Colors.white,
    ),
    scaffoldBackgroundColor: isDark ? const Color(0xFF0B1118) : const Color(0xFFF4F8FC),
    cardTheme: CardThemeData(
      elevation: 0,
      color: isDark ? const Color(0xFF121D29) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isDark ? const Color(0xFF26394B) : const Color(0xFFD5E0E9)),
      ),
    ),
  );
}

class EresHome extends StatefulWidget {
  const EresHome({super.key, required this.settings, required this.onThemeChanged});
  final EresSettings settings;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<EresHome> createState() => _EresHomeState();
}

class _EresHomeState extends State<EresHome> {
  int tab = 0;
  late String route;
  final controller = TextEditingController();
  final aiService = EresAiService();
  final voiceService = EresOfflineVoiceService();
  final memoryService = EresMemoryService();
  final List<Map<String, String>> conversation = [];
  bool sending = false;
  bool listening = false;
  bool preparingVoice = false;

  @override
  void initState() {
    super.initState();
    route = widget.settings.preferredBrain == 'cloud' ? 'Cloud' : 'Local';
    _restoreConversation();
  }

  Future<void> _restoreConversation() async {
    final saved = await memoryService.load();
    if (!mounted) return;
    setState(() { conversation..clear()..addAll(saved); });
  }

  Future<void> _sendPrompt() async {
    final prompt = controller.text.trim();
    if (prompt.isEmpty || sending) return;
    EresNativeBridge.updateLiveIslandStatus('O‘ylayapti');
    setState(() {
      conversation.add({'role': 'user', 'text': prompt});
      controller.clear();
      sending = true;
    });
    unawaited(memoryService.save(List<Map<String, String>>.from(conversation)));
    try {
      final answer = await aiService.send(
        brain: route.toLowerCase(),
        prompt: prompt,
        history: List<Map<String, String>>.unmodifiable(conversation),
      );
      if (!mounted) return;
      setState(() => conversation.add({'role': 'assistant', 'text': answer}));
      unawaited(memoryService.save(conversation));
      EresNativeBridge.updateLiveIslandStatus('Javob tayyor');
    } catch (error) {
      if (!mounted) return;
      setState(() => conversation.add({'role': 'error', 'text': error.toString()}));
      EresNativeBridge.updateLiveIslandStatus('Xatolik');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> _startVoiceInput() async {
    if (preparingVoice) return;
    if (listening) {
      await _stopVoiceInput();
      return;
    }
    setState(() => preparingVoice = true);
    EresNativeBridge.updateLiveIslandStatus('Ovoz modeli tayyorlanmoqda');
    try {
      await voiceService.prepareModel();
      if (!mounted) return;
      await voiceService.start(onPartial: (text) {
        if (mounted) setState(() => controller.text = text);
      });
      if (!mounted) return;
      setState(() => listening = true);
      EresNativeBridge.updateLiveIslandStatus('O‘zbekcha tinglayapti · Offline');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ovoz tizimi: $error')),
      );
      EresNativeBridge.updateLiveIslandStatus('Ovoz tizimi xatosi');
    } finally {
      if (mounted) setState(() => preparingVoice = false);
    }
  }

  Future<void> _stopVoiceInput() async {
    try {
      final text = await voiceService.stop();
      if (!mounted) return;
      if (text.isNotEmpty) controller.text = text;
      setState(() => listening = false);
      EresNativeBridge.updateLiveIslandStatus('Ovoz matnga aylantirildi');
    } catch (error) {
      if (!mounted) return;
      setState(() => listening = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ovoz yozuvini yakunlashda xato: $error')),
      );
    }
  }

  @override
  void dispose() {
    unawaited(voiceService.dispose());
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homePage(context),
      CapabilityCenterPage(settings: widget.settings),
      const EresTasksPage(),
      _SettingsPage(settings: widget.settings, onThemeChanged: widget.onThemeChanged, aiService: aiService, memoryService: memoryService),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [
          Icon(Icons.blur_circular, size: 25),
          SizedBox(width: 9),
          Text('ERES', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
        ]),
        actions: [
          IconButton(
            tooltip: 'Suhbatni tozalash',
            onPressed: sending || conversation.isEmpty ? null : () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Suhbatni tozalaysizmi?'),
                  content: const Text('Mahalliy saqlangan suhbat tarixi ham o‘chiriladi.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Bekor qilish')),
                    FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Tozalash')),
                  ],
                ),
              );
              if (confirm != true) return;
              await memoryService.clear();
              if (mounted) setState(conversation.clear);
            },
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
          IconButton(
            tooltip: 'Diagnostika',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DiagnosticsPage())),
            icon: const Icon(Icons.health_and_safety_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(.035, 0), end: Offset.zero).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(key: ValueKey(tab), child: pages[tab]),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.tune), label: 'Imkoniyatlar'),
          NavigationDestination(icon: Icon(Icons.task_alt), label: 'Vazifalar'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Sozlama'),
        ],
      ),
    );
  }

  Widget _homePage(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
    children: [
      Text('Xush kelibsiz', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 5),
      Text('Bugun nimani amalga oshiramiz?', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height: 18),
      Card(child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Icon(Icons.memory), const SizedBox(width: 8), const Text('Faol miya', style: TextStyle(fontWeight: FontWeight.w800)), const Spacer(), _Tag(route.toUpperCase())]),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Local', label: Text('Local'), icon: Icon(Icons.phone_android)),
              ButtonSegment(value: 'Cloud', label: Text('Cloud'), icon: Icon(Icons.cloud_outlined)),
            ],
            selected: {route},
            onSelectionChanged: (v) async { setState(() => route = v.first); await widget.settings.setPreferredBrain(v.first.toLowerCase()); },
          ),
          const SizedBox(height: 8),
          Text(route == 'Local'
              ? 'Ollama manzili va model nomi Sozlamalarda ko‘rsatiladi. Model ishga tushgan bo‘lishi kerak.'
              : 'Cloud API provider va kalit Sozlamalarda kiritiladi. So‘rov internet orqali yuboriladi.',
            style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ]),
      )),
      const SizedBox(height: 22),
      Center(child: Column(children: [
        EresOrb(state: listening ? 'listening' : sending ? 'thinking' : 'idle'),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Text(
            listening ? 'ERES tinglayapti' : sending ? 'ERES o‘ylayapti' : preparingVoice ? 'Ovoz tizimi tayyorlanmoqda' : 'ERES tayyor',
            key: ValueKey('${listening}_${sending}_${preparingVoice}'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        Text(
          listening ? 'O‘zbekcha · Offline' : route == 'Local' ? 'Local AI rejimi' : 'Cloud AI rejimi',
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ])),
      const SizedBox(height: 20),
      ...conversation.map((message) => Align(
        alignment: message['role'] == 'user' ? Alignment.centerRight : Alignment.centerLeft,
        child: Card(
          color: message['role'] == 'error'
              ? Theme.of(context).colorScheme.errorContainer
              : message['role'] == 'user'
                  ? Theme.of(context).colorScheme.primaryContainer
                  : null,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(message['text'] ?? '')),
                if (message['role'] == 'assistant') ...[
                  IconButton(
                    tooltip: 'Javobdan nusxa olish',
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: message['text'] ?? ''));
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Javob nusxalandi.')),
                      );
                    },
                    icon: const Icon(Icons.copy_outlined),
                  ),
                  IconButton(
                    tooltip: 'Javobni ovoz chiqarib o‘qish',
                    onPressed: () async {
                      final status = await EresNativeBridge.speakText(message['text'] ?? '');
                      if (!mounted) return;
                      if (status != 'speaking') {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(status == 'uzbek_voice_unavailable'
                              ? 'Qurilmada o‘zbekcha TTS ovozi yo‘q.'
                              : 'Ovoz chiqarish holati: $status')),
                        );
                      }
                    },
                    icon: const Icon(Icons.volume_up_outlined),
                  ),
                ],
              ],
            ),
          ),
        ),
      )),
      if (sending) const Padding(
        padding: EdgeInsets.all(12),
        child: Row(children: [SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)), SizedBox(width: 10), Text('ERES javob tayyorlamoqda…')]),
      ),
      if (preparingVoice) Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('O‘zbekcha offline model tayyorlanmoqda. Birinchi marta model yuklanadi.'),
          const SizedBox(height: 5),
          const LinearProgressIndicator(),
        ]),
      ),
      Card(child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Expanded(child: TextField(controller: controller, minLines: 1, maxLines: 4, decoration: const InputDecoration(hintText: 'ERES’ga xabar yozing…', border: InputBorder.none))),
          IconButton(
            tooltip: listening ? 'Tinglashni to‘xtatish' : 'Ovoz orqali yozish',
            onPressed: preparingVoice ? null : _startVoiceInput,
            icon: preparingVoice
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(listening ? Icons.stop_circle : Icons.mic_none, color: listening ? Colors.redAccent : null),
          ),
          IconButton(
            tooltip: 'Yuborish',
            onPressed: sending ? null : _sendPrompt,
            icon: sending ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.arrow_upward),
          ),
        ]),
      )),
      const SizedBox(height: 18),
      Text('Tezkor kirish', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 1.8,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        children: [
          _QuickCard(icon: Icons.graphic_eq, title: 'Ovoz', detail: 'Offline Whisper', onTap: _startVoiceInput),
          _QuickCard(icon: Icons.bubble_chart, title: 'Live Island', detail: 'Boshqarish', onTap: () => setState(() => tab = 1)),
          _QuickCard(icon: Icons.memory, title: 'Xotira', detail: 'Mahalliy suhbatlar', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MemoryPage(service: memoryService)))),
          _QuickCard(icon: Icons.security, title: 'Xavfsizlik', detail: 'Ruxsatlar va test', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DiagnosticsPage()))),
        ],
      ),
    ],
  );
}

class CapabilityCenterPage extends StatefulWidget {
  const CapabilityCenterPage({super.key, required this.settings});
  final EresSettings settings;
  @override
  State<CapabilityCenterPage> createState() => _CapabilityCenterPageState();
}

class _CapabilityCenterPageState extends State<CapabilityCenterPage> {
  Map<String, dynamic> native = const {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final state = await EresNativeBridge.permissionSnapshot();
    if (!mounted) return;
    setState(() { native = state; loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final items = <_Capability>[
      _Capability('Mikrofon', 'Ovozli suhbat va foydalanuvchi boshlagan buyruqlar.', Icons.mic, native['microphone'] == true ? 'Ruxsat berilgan' : 'Ruxsat kerak', true),
      const _Capability('Nutqni tanish · Whisper', 'O‘zbekcha nutqni qurilmaning o‘zida oflayn matnga aylantirish.', Icons.graphic_eq, 'Birinchi ishga tushirishda model yuklanadi', false),
      const _Capability('Egasi ovozi · CAM++', 'Ovoz profilini mahalliy boshqarish.', Icons.record_voice_over, 'Namuna kerak', false),
      const _Capability('Ovozli javob · Android TTS', 'Qurilmadagi TTS dvigateli orqali javobni o‘qish.', Icons.volume_up, 'O‘zbekcha ovoz mavjudligi qurilmaga bog‘liq', false),
      const _Capability('Uyg‘otish · ERES, eshit!', 'Ovozga moslash va foydalanuvchi yoqadigan wake phrase.', Icons.hearing, 'Kalibrlash kerak', false),
      const _Capability('Shovqin filtri · GTCRN', 'Mikrofon shovqinini kamaytirish.', Icons.graphic_eq_outlined, 'O‘chirilgan', false),
      const _Capability('Ovozni ajratish', 'Ovoz oqimida tanlangan ovozni ajratish.', Icons.spatial_audio, 'Ovoz pipeline ulanmagan', false),
      const _Capability('Ekran boshqaruvi', 'Accessibility orqali qo‘llab-quvvatlanadigan UI yordami.', Icons.accessibility_new, 'Xizmat ulanmagan', false),
      const _Capability('Ekrandagi matn · OCR', 'Rasm va ekrandagi matnni aniqlash.', Icons.document_scanner, 'OCR engine ulanmagan', false),
      const _Capability('Onlayn AI', 'Cloud model; so‘rovdan oldin ma’lumot uzatilishi ko‘rsatiladi.', Icons.cloud, 'Provider sozlanmagan', false),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('AI imkoniyatlari', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        const Text('Holat faqat tekshirilgan integratsiyaga qarab ko‘rsatiladi.'),
        const SizedBox(height: 14),
        Card(child: Column(children: [
          ListTile(
            leading: const Icon(Icons.security),
            title: const Text('Android ruxsatlari'),
            subtitle: Text(loading ? 'Tekshirilmoqda…' : 'Mikrofon: ${native['microphone'] == true ? 'Ruxsat berilgan' : 'Ruxsat yo‘q'} · Bildirishnoma: ${native['notifications'] == true ? 'Ruxsat berilgan' : 'Ruxsat yo‘q'}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DiagnosticsPage())),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Live Island'),
            subtitle: Text(native['liveIslandRunning'] == true
                ? 'Faol: floating panel yoki bildirishnoma ishlayapti.'
                : 'O‘chiq. Yoqilganda doimiy bildirishnoma ishga tushadi.'),
            value: native['liveIslandRunning'] == true,
            onChanged: (v) async {
              if (v) {
                final result = await EresNativeBridge.startLiveIsland();
                await widget.settings.setLiveIslandEnabled(true);
                if (!mounted) return;
                if (result == 'started_notification_only') {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Live Island bildirishnoma rejimida ishga tushdi. Suzuvchi panel uchun overlay ruxsati kerak.')));
                }
              } else {
                await EresNativeBridge.stopLiveIsland();
                await widget.settings.setLiveIslandEnabled(false);
              }
              await Future<void>.delayed(const Duration(milliseconds: 350));
              if (!mounted) return;
              await _refresh();
            },
          ),
        ])),
        const SizedBox(height: 12),
        ...items.map((item) => Card(child: ListTile(
          leading: Icon(item.icon),
          title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('${item.description}\n${item.status}'),
          isThreeLine: true,
          trailing: item.permission ? const Icon(Icons.chevron_right) : const Icon(Icons.lock_outline),
          onTap: item.permission ? () async {
            await EresNativeBridge.requestMicrophone();
            await _refresh();
          } : () => _showInfo(context, item.name, '${item.status}. Bu imkoniyat keyingi integratsiya bosqichida ulanadi.'),
        ))),
      ],
    );
  }
}

class DiagnosticsPage extends StatefulWidget {
  const DiagnosticsPage({super.key});
  @override
  State<DiagnosticsPage> createState() => _DiagnosticsPageState();
}

class _DiagnosticsPageState extends State<DiagnosticsPage> {
  Map<String, dynamic> snapshot = {};
  bool loading = true;
  @override
  void initState() { super.initState(); refresh(); }
  Future<void> refresh() async {
    await EresNativeBridge.refreshLiveIsland();
    final result = await EresNativeBridge.permissionSnapshot();
    if (!mounted) return;
    setState(() { snapshot = result; loading = false; });
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ruxsatlar va diagnostika')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Card(child: Column(children: [
        _PermissionRow('Mikrofon', snapshot['microphone'], loading),
        _PermissionRow('Bildirishnomalar', snapshot['notifications'], loading),
        _PermissionRow('Boshqa ilovalar ustida ko‘rsatish', snapshot['overlay'], loading),
        _PermissionRow('Accessibility xizmati', snapshot['accessibility'], loading),
        ListTile(leading: Icon(snapshot['liveIslandRunning'] == true ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: snapshot['liveIslandRunning'] == true ? Colors.green : Colors.grey), title: const Text('Live Island xizmati'), subtitle: Text(loading ? 'Tekshirilmoqda…' : snapshot['liveIslandRunning'] == true ? 'Faol' : 'To‘xtatilgan')),
      ])),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: refresh, icon: const Icon(Icons.refresh), label: const Text('Holatni qayta tekshirish')),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () async {
          final availability = await EresNativeBridge.voiceAvailability();
          if (!mounted) return;
          if (availability['uzbekTtsAvailable'] == true) {
            final status = await EresNativeBridge.speakText('Salom. Men ERES yordamchisiman. Ovoz tizimi sinovdan o‘tdi.');
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('O‘zbekcha TTS: $status')));
          } else {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Qurilmada o‘zbekcha TTS ovozi topilmadi. Android TTS sozlamalaridan ovoz paketini tekshiring.')));
          }
        },
        icon: const Icon(Icons.record_voice_over),
        label: const Text('O‘zbekcha ovozni sinash'),
      ),
      const SizedBox(height: 8),
      FilledButton.icon(onPressed: () async { await EresNativeBridge.requestNotifications(); }, icon: const Icon(Icons.notifications_active_outlined), label: const Text('Bildirishnoma ruxsatini so‘rash')),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: () async { await EresNativeBridge.openOverlaySettings(); }, icon: const Icon(Icons.open_in_new), label: const Text('Suzuvchi panel ruxsatini sozlash')),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: () async { await EresNativeBridge.openAppSettings(); }, icon: const Icon(Icons.settings), label: const Text('Ilova sozlamalari')),
      const SizedBox(height: 14),
      const Text('Eslatma: ruxsatlar Android tomonidan boshqariladi. Ruxsat berish ilova hali amalga oshirmagan funksiyani avtomatik ishga tushirmaydi.'),
    ]),
  );
}

class _SettingsPage extends StatefulWidget {
  const _SettingsPage({required this.settings, required this.onThemeChanged, required this.aiService, required this.memoryService});
  final EresSettings settings;
  final ValueChanged<bool> onThemeChanged;
  final EresAiService aiService;
  final EresMemoryService memoryService;
  @override
  State<_SettingsPage> createState() => _SettingsPageState();
}
class _SettingsPageState extends State<_SettingsPage> {
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    Text('Sozlamalar', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
    Card(child: SwitchListTile(title: const Text('Dark mode'), value: widget.settings.darkMode, onChanged: (v) async { await widget.settings.setDarkMode(v); widget.onThemeChanged(v); setState(() {}); })),
    Card(child: ListTile(title: const Text('Live Island boshqaruvi'), subtitle: const Text('Faollashtirish va Android ruxsatlari'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CapabilityCenterPage(settings: widget.settings))))),
    Card(child: ListTile(title: const Text('Local / Cloud AI ulanishlari'), subtitle: const Text('Ollama serveri va Cloud provider sozlamalari'), leading: const Icon(Icons.memory), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BrainSettingsPage(service: widget.aiService))))),
    Card(child: ListTile(title: const Text('Mahalliy suhbat xotirasi'), subtitle: const Text('Suhbatlar faqat shu qurilmada saqlanadi'), leading: const Icon(Icons.history), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MemoryPage(service: widget.memoryService))))),
    Card(child: SwitchListTile(title: const Text('Javob matnini ko‘rsatish'), subtitle: const Text('Live Island kengaytirilganda javob preview'), value: widget.settings.showResponsePreview, onChanged: (v) async { await widget.settings.setShowResponsePreview(v); setState(() {}); })),
    Card(child: SwitchListTile(title: const Text('Ovoz animatsiyasi'), value: widget.settings.voiceAnimation, onChanged: (v) async { await widget.settings.setVoiceAnimation(v); setState(() {}); })),
    Card(child: ListTile(title: const Text('Ruxsatlar va diagnostika'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DiagnosticsPage())))),
    Card(child: ListTile(title: const Text('Maxfiylik'), subtitle: const Text('Cloud ulanishi faollashganda ma’lumot uzatilishi oldindan ko‘rsatiladi.'))),
  ]);
}

class EresOrb extends StatefulWidget {
  const EresOrb({super.key, this.state = 'idle'});
  final String state;
  @override
  State<EresOrb> createState() => _EresOrbState();
}
class _EresOrbState extends State<EresOrb> with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  );

  bool get _isActive => widget.state == 'listening' || widget.state == 'thinking';

  @override
  void initState() {
    super.initState();
    if (_isActive) controller.repeat();
  }

  @override
  void didUpdateWidget(covariant EresOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isActive && !controller.isAnimating) {
      controller.repeat();
    } else if (!_isActive && controller.isAnimating) {
      controller.stop();
      controller.value = 0;
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      width: 184,
      height: 184,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final phase = reduced ? 0.0 : controller.value * 6.283;
          final pulse = reduced
              ? 1.0
              : 1 + .025 * (0.5 + .5 * (phase == 0 ? 0 : math.sin(phase)));
          return CustomPaint(painter: _OrbPainter(phase, pulse, widget.state));
        },
      ),
    );
  }
}
class _OrbPainter extends CustomPainter {
  _OrbPainter(this.phase, this.pulse, this.state);
  final double phase;
  final double pulse;
  final String state;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final color = state == 'listening'
        ? const Color(0xFF52E0C0)
        : state == 'thinking'
            ? const Color(0xFF9B8CFF)
            : const Color(0xFF69B7FF);
    final radius = size.shortestSide * .29;
    final outer = radius * 1.72;
    final glow = Paint()
      ..color = color.withValues(alpha: state == 'idle' ? .12 : .22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);
    canvas.drawCircle(center, outer, glow);
    for (var ring = 0; ring < 3; ring++) {
      final r = radius * (1.28 + ring * .22);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = color.withValues(alpha: .13 - ring * .025)
          ..style = PaintingStyle.stroke
          ..strokeWidth = ring == 0 ? 1.5 : 1,
      );
    }
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 1.48),
      phase,
      2.15,
      false,
      Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 3.2..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 1.48),
      phase + math.pi,
      1.0,
      false,
      Paint()..color = const Color(0xFFD6EEFF).withValues(alpha: .8)..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.round,
    );
    final orbRect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius * pulse,
      Paint()..shader = RadialGradient(
        colors: [Color.lerp(Colors.white, color, .22)!, color, const Color(0xFF101B27)],
        stops: const [0, .48, 1],
      ).createShader(orbRect),
    );
    for (var i = 0; i < 4; i++) {
      final angle = phase * (i.isEven ? 1 : -.72) + i * math.pi / 2;
      final orbit = radius * (1.48 + (i % 2) * .12);
      final point = Offset(center.dx + math.cos(angle) * orbit, center.dy + math.sin(angle) * orbit);
      canvas.drawCircle(point, i == 0 ? 3.2 : 2.2, Paint()..color = color.withValues(alpha: .92));
    }
    canvas.drawCircle(center, radius * .20, Paint()..color = Colors.white.withValues(alpha: .78));
  }
  @override
  bool shouldRepaint(covariant _OrbPainter old) => old.phase != phase || old.pulse != pulse || old.state != state;
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => DecoratedBox(decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), child: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 10, fontWeight: FontWeight.w800))));
}
class _QuickCard extends StatelessWidget {
  const _QuickCard({required this.icon, required this.title, required this.detail, this.onTap});
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 7),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(detail, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    ),
  );
}
class _Capability {
  const _Capability(this.name, this.description, this.icon, this.status, this.permission);
  final String name, description, status; final IconData icon; final bool permission;
}
class _PermissionRow extends StatelessWidget {
  const _PermissionRow(this.name, this.granted, this.loading);
  final String name; final bool? granted; final bool loading;
  @override
  Widget build(BuildContext context) => ListTile(leading: Icon(granted == true ? Icons.check_circle : Icons.info_outline, color: granted == true ? Colors.green : Colors.orange), title: Text(name), subtitle: Text(loading ? 'Tekshirilmoqda…' : granted == true ? 'Ruxsat berilgan' : 'Ruxsat berilmagan'));
}
void _showInfo(BuildContext context, String title, String message) => showDialog<void>(context: context, builder: (context) => AlertDialog(title: Text(title), content: Text(message), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Yopish'))]));
