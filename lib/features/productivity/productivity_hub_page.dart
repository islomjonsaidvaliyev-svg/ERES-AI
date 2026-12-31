import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../core/services/device_command_service.dart';
import '../../core/services/local_reminder_service.dart';
import '../../core/theme/eres_colors.dart';

const _ink = EresColors.pureWhite, _muted = EresColors.mutedGray, _blue = EresColors.electricViolet, _bg = EresColors.obsidianBlack;

class ProductivityHubPage extends StatefulWidget {
  const ProductivityHubPage({super.key});
  @override
  State<ProductivityHubPage> createState() => _ProductivityHubPageState();
}

class _ProductivityHubPageState extends State<ProductivityHubPage> {
  static const _notesKey = 'eres_smart_notes_v1', _routinesKey = 'eres_routines_v1';
  final _speech = SpeechToText();
  final _command = DeviceCommandService();
  final _notes = <Map<String, String>>[], _routines = <Map<String, String>>[];
  final _voiceText = TextEditingController();
  bool _loading = true, _listening = false;
  String _clipboard = '', _voiceStatus = 'Mikrofon tugmasini bosib buyruq ayting.', _voiceReply = '';
  final _apps = const <({String name, String packageName, IconData icon})>[
    (name: 'Telegram', packageName: 'org.telegram.messenger', icon: Icons.send_rounded),
    (name: 'YouTube', packageName: 'com.google.android.youtube', icon: Icons.play_circle_fill_rounded),
    (name: 'Chrome', packageName: 'com.android.chrome', icon: Icons.language_rounded),
    (name: 'Maps', packageName: 'com.google.android.apps.maps', icon: Icons.map_rounded),
    (name: 'Kamera', packageName: 'com.android.camera', icon: Icons.camera_alt_rounded),
    (name: 'Kalkulyator', packageName: 'com.google.android.calculator', icon: Icons.calculate_rounded),
    (name: 'Gmail', packageName: 'com.google.android.gm', icon: Icons.mail_rounded),
    (name: 'Sozlamalar', packageName: 'com.android.settings', icon: Icons.settings_rounded),
  ];

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _speech.stop(); _voiceText.dispose(); super.dispose(); }

  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final n = jsonDecode(p.getString(_notesKey) ?? '[]');
      final r = jsonDecode(p.getString(_routinesKey) ?? '[]');
      if (n is List) _notes.addAll(n.whereType<Map>().map((e) => Map<String, String>.from(e.map((k,v) => MapEntry(k.toString(),v.toString())))));
      if (r is List) _routines.addAll(r.whereType<Map>().map((e) => Map<String, String>.from(e.map((k,v) => MapEntry(k.toString(),v.toString())))));
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }
  Future<void> _saveNotes() async { final p = await SharedPreferences.getInstance(); await p.setString(_notesKey, jsonEncode(_notes)); }
  Future<void> _saveRoutines() async { final p = await SharedPreferences.getInstance(); await p.setString(_routinesKey, jsonEncode(_routines)); }
  void _toast(String s) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s))); }

  Future<void> _readClipboard() async {
    try { final d = await Clipboard.getData(Clipboard.kTextPlain); setState(() => _clipboard = d?.text ?? ''); if (_clipboard.isEmpty) _toast('Clipboard ichida matn topilmadi.'); }
    catch (e) { _toast('Clipboard o‘qilmadi: ' + e.toString()); }
  }
  Future<void> _saveClipboard() async {
    if (_clipboard.trim().isEmpty) { await _readClipboard(); if (_clipboard.trim().isEmpty) return; }
    _notes.insert(0, {'id': DateTime.now().microsecondsSinceEpoch.toString(), 'title': 'Clipboard qaydi', 'body': _clipboard, 'createdAt': DateTime.now().toIso8601String()});
    setState(() {}); await _saveNotes(); _toast('Matn Smart Notes’ga saqlandi.');
  }
  Future<void> _openApp(String package, String name) async {
    try { await DeviceCommandService.openPackage(package); }
    catch (e) { _toast(name + ' ochilmadi: ' + e.toString()); }
  }

  Future<void> _startVoice() async {
    try {
      if (!(await Permission.microphone.request()).isGranted) { _toast('Mikrofon ruxsati kerak.'); return; }
      final ok = await _speech.initialize(
        onStatus: (s) { if (mounted) setState(() { _listening = s == 'listening'; _voiceStatus = _listening ? 'Tinglayapman…' : 'Tinglash yakunlandi.'; }); },
        onError: (e) { if (mounted) setState(() { _listening = false; _voiceStatus = 'Ovoz xatosi: ' + e.errorMsg; }); },
      );
      if (!ok) { setState(() => _voiceStatus = 'Speech recognition xizmati mavjud emas.'); return; }
      setState(() { _voiceReply = ''; _voiceStatus = 'Buyruqni ayting…'; _listening = true; });
      await _speech.listen(listenFor: const Duration(seconds: 25), pauseFor: const Duration(seconds: 4), onResult: (r) async {
        if (!mounted) return;
        _voiceText.text = r.recognizedWords;
        if (r.finalResult) { await _speech.stop(); if (!mounted) return; setState(() => _listening = false); await _runVoice(r.recognizedWords); }
      });
    } catch (e) { if (mounted) setState(() { _listening = false; _voiceStatus = 'Voice xatosi: ' + e.toString(); }); }
  }
  Future<void> _runVoice(String words) async {
    try {
      final reply = await _command.handle(context, words);
      if (mounted) setState(() { _voiceReply = reply ?? 'Buyruq tushunilmadi. “Telegramni och” yoki “soat 07:30 ga budilnik qo‘y” deb ayting.'; _voiceStatus = 'Buyruq qayta ishlandi.'; });
    } catch (e) { if (mounted) setState(() => _voiceReply = 'Buyruq bajarilmadi: ' + e.toString()); }
  }
  Future<void> _stopVoice() async { await _speech.stop(); if (mounted) setState(() { _listening = false; _voiceStatus = 'Tinglash to‘xtatildi.'; }); }

  Future<void> _addNote() async {
    final t = TextEditingController(), b = TextEditingController();
    final v = await showDialog<List<String>>(context: context, builder: (c) => AlertDialog(
      title: const Text('Yangi qayd'), content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: t, autofocus: true, decoration: const InputDecoration(labelText: 'Sarlavha')),
        TextField(controller: b, minLines: 3, maxLines: 6, decoration: const InputDecoration(labelText: 'Matn')),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Bekor qilish')), FilledButton(onPressed: () => Navigator.pop(c,[t.text.trim(),b.text.trim()]), child: const Text('Saqlash'))],
    ));
    t.dispose(); b.dispose();
    if (v == null || (v[0].isEmpty && v[1].isEmpty)) return;
    setState(() => _notes.insert(0, {'id': DateTime.now().microsecondsSinceEpoch.toString(), 'title': v[0].isEmpty ? 'Yangi qayd' : v[0], 'body': v[1], 'createdAt': DateTime.now().toIso8601String()}));
    await _saveNotes();
  }
  Future<void> _deleteNote(String id) async { setState(() => _notes.removeWhere((n) => n['id'] == id)); await _saveNotes(); }

  Future<void> _addRoutine() async {
    final t = TextEditingController(), d = TextEditingController();
    String package = _apps.first.packageName; DateTime? at;
    final ok = await showDialog<bool>(context: context, builder: (c) => StatefulBuilder(builder: (c, refresh) => AlertDialog(
      title: const Text('Yangi Routine'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: t, autofocus: true, decoration: const InputDecoration(labelText: 'Routine nomi')),
        TextField(controller: d, decoration: const InputDecoration(labelText: 'Eslatma (ixtiyoriy)')),
        DropdownButtonFormField<String>(value: package, decoration: const InputDecoration(labelText: 'Ochish uchun ilova'), items: _apps.map((a) => DropdownMenuItem(value: a.packageName, child: Text(a.name))).toList(), onChanged: (v) { if (v != null) refresh(() => package = v); }),
        OutlinedButton.icon(onPressed: () async {
          final date = await showDatePicker(context: c, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
          if (date == null || !c.mounted) return;
          final time = await showTimePicker(context: c, initialTime: TimeOfDay.now());
          if (time != null) refresh(() => at = DateTime(date.year,date.month,date.day,time.hour,time.minute));
        }, icon: const Icon(Icons.schedule), label: Text(at == null ? 'Bir martalik eslatma vaqtini tanlash' : at.toString())),
        const Text('Eslatma kelganda Android ilovani o‘zi ochmaydi. Routine kartasini bosib ishga tushirasiz.', style: TextStyle(fontSize: 11,color: _muted)),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(c,false), child: const Text('Bekor')), FilledButton(onPressed: () => Navigator.pop(c,true), child: const Text('Saqlash'))],
    )));
    final title = t.text.trim(), detail = d.text.trim(); t.dispose(); d.dispose();
    if (ok != true || title.isEmpty) return;
    final item = {'id': DateTime.now().microsecondsSinceEpoch.toString(), 'title': title, 'detail': detail, 'package': package, 'at': at?.toIso8601String() ?? ''};
    setState(() => _routines.insert(0,item)); await _saveRoutines();
    if (at != null) {
      try { await LocalReminderService.instance.schedule(id: at!.millisecondsSinceEpoch.remainder(2147483647), title: title, body: detail.isEmpty ? 'ERES Routine eslatmasi.' : detail, scheduledAt: at!); _toast('Routine va eslatma saqlandi.'); }
      catch (e) { _toast('Routine saqlandi, eslatma qo‘yilmadi: ' + e.toString()); }
    }
  }
  Future<void> _runRoutine(Map<String,String> r) async {
    final app = _apps.where((a) => a.packageName == r['package']);
    if (app.isNotEmpty) await _openApp(app.first.packageName, app.first.name);
  }
  Future<void> _deleteRoutine(Map<String,String> r) async {
    final at = DateTime.tryParse(r['at'] ?? '');
    if (at != null) await LocalReminderService.instance.cancel(at.millisecondsSinceEpoch.remainder(2147483647));
    setState(() => _routines.removeWhere((x) => x['id'] == r['id'])); await _saveRoutines();
  }
  Future<void> _notifications() async {
    try {
      final items = await LocalReminderService.instance.pending(); if (!mounted) return;
      await showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (c) => SafeArea(child: SizedBox(height: MediaQuery.of(c).size.height*.62, child: Column(children: [
        const ListTile(title: Text('ERES Notification Center',style: TextStyle(fontWeight: FontWeight.w800)),subtitle: Text('Faqat ERES eslatmalari.')),
        Expanded(child: items.isEmpty ? const Center(child: Text('Kutilayotgan eslatma yo‘q.')) : ListView(children: items.map((n) => ListTile(
          leading: const Icon(Icons.notifications_active_outlined,color: _blue), title: Text(n.title ?? 'ERES'), subtitle: Text(n.body ?? ''),
          trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () async { await LocalReminderService.instance.cancel(n.id); if (c.mounted) Navigator.pop(c); if (mounted) _notifications(); }),
        )).toList())),
      ]))));
    } catch (e) { _toast('Bildirishnomalar ochilmadi: ' + e.toString()); }
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(length: 7, child: Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(backgroundColor: _bg, title: const Text('ERES Hub',style: TextStyle(color: _ink,fontWeight: FontWeight.w900)), actions: [IconButton(onPressed: _notifications, icon: const Icon(Icons.notifications_none,color: _ink))],
      bottom: const TabBar(isScrollable: true,labelColor: _blue,unselectedLabelColor: _muted,indicatorColor: _blue,tabs: [
        Tab(icon: Icon(Icons.content_paste),text:'Clipboard'),Tab(icon: Icon(Icons.bolt),text:'Quick'),Tab(icon: Icon(Icons.apps),text:'Apps'),Tab(icon: Icon(Icons.mic_none),text:'Voice'),Tab(icon: Icon(Icons.sticky_note_2_outlined),text:'Notes'),Tab(icon: Icon(Icons.auto_awesome_motion),text:'Routines'),Tab(icon: Icon(Icons.notifications_outlined),text:'Inbox'),
      ])),
    body: _loading ? const Center(child:CircularProgressIndicator()) : TabBarView(children: [_clipboardTab(),_quickTab(),_appsTab(),_voiceTab(),_notesTab(),_routinesTab(),_inboxTab()]),
  ));

  Widget _list(List<Widget> children) => ListView(padding: const EdgeInsets.all(17),children: children);
  Widget _intro(String title,String body,IconData icon) => Container(margin: const EdgeInsets.only(bottom:14),padding: const EdgeInsets.all(16),decoration: BoxDecoration(gradient: const LinearGradient(colors:[EresColors.charcoalSurface,EresColors.subtleViolet]),borderRadius: BorderRadius.circular(20)),child: Row(children:[Icon(icon,color:_blue,size:29),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w800,color:_ink,fontSize:16)),const SizedBox(height:4),Text(body,style:const TextStyle(color:_muted,fontSize:12))]))]));
  Widget _tile(IconData icon,String title,String subtitle,VoidCallback tap) => Card(color:EresColors.charcoalSurface,elevation:0,child:ListTile(leading:Icon(icon,color:_blue),title:Text(title,style:const TextStyle(color:_ink,fontWeight:FontWeight.w700)),subtitle:Text(subtitle,style:const TextStyle(color:_muted,fontSize:11)),trailing:const Icon(Icons.chevron_right,color:_muted),onTap:tap));

  Widget _clipboardTab() => _list([
    _intro('Smart Clipboard','Matnni faqat siz tugmani bosganda o‘qiydi.',Icons.content_paste),
    FilledButton.icon(onPressed:_readClipboard,icon:const Icon(Icons.refresh),label:const Text('Clipboard matnini olish')),
    const SizedBox(height:12),
    Container(width:double.infinity,padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:EresColors.charcoalSurface,borderRadius:BorderRadius.circular(17)),child:SelectableText(_clipboard.isEmpty?'Clipboard matni bu yerda ko‘rinadi.':_clipboard)),
    OutlinedButton.icon(onPressed:_clipboard.isEmpty?null:() async { await Clipboard.setData(ClipboardData(text:_clipboard)); _toast('Nusxalandi.'); },icon:const Icon(Icons.copy),label:const Text('Nusxalash')),
    OutlinedButton.icon(onPressed:_clipboard.isEmpty?null:_saveClipboard,icon:const Icon(Icons.note_add),label:const Text('Smart Notes’ga saqlash')),
    const Text('Clipboard avtomatik kuzatilmaydi. Android maxfiylik cheklovlari saqlanadi.',style:TextStyle(color:_muted,fontSize:11)),
  ]);
  Widget _quickTab() => _list([_intro('Quick Actions','Tezkor Android ilovalarini bir bosishda oching.',Icons.bolt),..._apps.take(6).map((a)=>_tile(a.icon,a.name,'Ilovani ochish',()=>_openApp(a.packageName,a.name))),_tile(Icons.settings,'Android sozlamalari','Qurilma sozlamalari',()=>_openApp('com.android.settings','Sozlamalar'))]);
  Widget _appsTab() => _list([_intro('App Shortcuts','ERES ichidan sevimli ilovalarni oching.',Icons.apps),..._apps.map((a)=>_tile(a.icon,a.name,a.packageName,()=>_openApp(a.packageName,a.name))),const Text('Ilova o‘rnatilmagan bo‘lsa, Android xabar beradi.',style:TextStyle(color:_muted,fontSize:11))]);
  Widget _voiceTab() => _list([
    _intro('Voice Commands','Foydalanuvchi bosganda qisqa ovozli buyruq tinglaydi.',Icons.mic),
    Container(width:double.infinity,padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:EresColors.charcoalSurface,borderRadius:BorderRadius.circular(18)),child:Column(children:[Icon(_listening?Icons.graphic_eq:Icons.mic_none,size:48,color:_blue),Text(_voiceStatus,textAlign:TextAlign.center),const SizedBox(height:10),FilledButton.icon(onPressed:_listening?_stopVoice:_startVoice,icon:Icon(_listening?Icons.stop:Icons.mic),label:Text(_listening?'To‘xtatish':'Buyruq aytish'))])),
    const SizedBox(height:12),TextField(controller:_voiceText,readOnly:true,minLines:2,maxLines:4,decoration:const InputDecoration(labelText:'Tanishilgan buyruq',filled:true,fillColor:EresColors.charcoalSurface)),
    if(_voiceReply.isNotEmpty) Padding(padding:const EdgeInsets.only(top:12),child:Text(_voiceReply,style:const TextStyle(color:_ink))),
    const Text('Misol: “Telegramni och”, “budilnik qo‘y”, “internetdan qidir”. Tilni tanish Android speech xizmatiga bog‘liq.',style:TextStyle(color:_muted,fontSize:11)),
  ]);
  Widget _notesTab() => _list([_intro('Smart Notes','Qaydlar lokal xotirada saqlanadi.',Icons.sticky_note_2),FilledButton.icon(onPressed:_addNote,icon:const Icon(Icons.add),label:const Text('Yangi qayd')),if(_notes.isEmpty) const Text('Hozircha qayd yo‘q.',textAlign:TextAlign.center),..._notes.map((n)=>Card(color:EresColors.charcoalSurface,elevation:0,child:ListTile(title:Text(n['title']??'Qayd',style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text(n['body']??'',maxLines:4,overflow:TextOverflow.ellipsis),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>_deleteNote(n['id']??'')))))]);
  Widget _routinesTab() => _list([_intro('Routine Automation','Ilova shortcut’i va ixtiyoriy bir martalik eslatma.',Icons.auto_awesome_motion),FilledButton.icon(onPressed:_addRoutine,icon:const Icon(Icons.add),label:const Text('Routine yaratish')),if(_routines.isEmpty) const Text('Hozircha routine yo‘q.',textAlign:TextAlign.center),..._routines.map((r)=>Card(color:EresColors.charcoalSurface,elevation:0,child:ListTile(leading:const Icon(Icons.play_circle_outline,color:_blue),title:Text(r['title']??'Routine',style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text((r['detail']??'')+'\n'+(r['at']??''),style:const TextStyle(fontSize:11)),isThreeLine:true,onTap:()=>_runRoutine(r),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>_deleteRoutine(r))))),const Text('Android xavfsizlik siyosati sabab reja vaqti kelganda boshqa ilova avtomatik ochilmaydi. Eslatma kelgach routine’ni o‘zingiz ishga tushirasiz.',style:TextStyle(color:_muted,fontSize:11))]);
  Widget _inboxTab() => _list([_intro('Notification Center','ERES yaratgan mahalliy bildirishnomalarni ko‘ring.',Icons.notifications),_tile(Icons.notifications_active_outlined,'Eslatmalar ro‘yxati','Ko‘rish va bekor qilish',_notifications),const Text('Boshqa ilovalarning bildirishnomalarini o‘qimaydi. Buning uchun alohida Android Notification Access servisi va maxsus ruxsat kerak.',style:TextStyle(color:_muted,fontSize:11))]);
}
