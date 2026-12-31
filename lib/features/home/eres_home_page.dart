import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/eres_theme.dart';

class EresHomePage extends StatefulWidget {
  const EresHomePage({
    super.key,
    required this.onOpenChat,
    required this.onOpenReminders,
    required this.onOpenSettings,
    required this.onOpenControl,
    required this.onOpenMemory,
    required this.onSendCommand,
  });

  final VoidCallback onOpenChat;
  final VoidCallback onOpenReminders;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenControl;
  final VoidCallback onOpenMemory;
  final ValueChanged<String> onSendCommand;

  @override
  State<EresHomePage> createState() => _EresHomePageState();
}

class _EresHomePageState extends State<EresHomePage> {
  final _command = TextEditingController();
  final Set<String> _visibleModules = {'chat', 'control', 'web', 'vision', 'tasks', 'security'};

  @override
  void initState() {
    super.initState();
    _loadDashboardModules();
  }

  Future<void> _loadDashboardModules() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('eres_home_modules');
    if (!mounted || saved == null) return;
    setState(() {
      _visibleModules
        ..clear()
        ..addAll(saved);
    });
  }

  Future<void> _setModuleVisible(String key, bool visible) async {
    setState(() {
      if (visible) {
        _visibleModules.add(key);
      } else {
        _visibleModules.remove(key);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('eres_home_modules', _visibleModules.toList());
  }

  void _editDashboard() {
    const options = <(String, String)>[
      ('chat', 'AI Chat'),
      ('control', 'Phone Control'),
      ('web', 'Web Intelligence'),
      ('vision', 'Vision AI'),
      ('tasks', 'Tasks & Reminders'),
      ('security', 'Security'),
    ];
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 38, height: 4, decoration: BoxDecoration(color: _muted.withValues(alpha: .4), borderRadius: BorderRadius.circular(8))),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: Text('Home vidjetlari', style: TextStyle(color: _text, fontSize: 18, fontWeight: FontWeight.w800))),
                  Text('${_visibleModules.length}/${options.length}', style: TextStyle(color: EresColors.iceBlue, fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: options.map((option) => CheckboxListTile(
                      value: _visibleModules.contains(option.$1),
                      activeColor: EresColors.iceBlue,
                      checkColor: EresColors.deep,
                      title: Text(option.$2, style: TextStyle(color: _text, fontWeight: FontWeight.w600)),
                      onChanged: (value) {
                        _setModuleVisible(option.$1, value ?? false);
                        setSheetState(() {});
                      },
                    )).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(sheetContext), child: const Text('Tayyor'))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _command.dispose();
    super.dispose();
  }

  Color get _text => Theme.of(context).brightness == Brightness.dark
      ? EresColors.frostWhite
      : EresColors.darkText;
  Color get _muted => Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF9BB7CA)
      : const Color(0xFF718DA3);

  void _sendCommand() {
    final prompt = _command.text.trim();
    if (prompt.isEmpty) {
      widget.onOpenChat();
      return;
    }
    widget.onSendCommand(prompt);
    _command.clear();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [EresColors.frost, EresColors.iceBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(color: EresColors.iceBlue.withValues(alpha: .25), blurRadius: 20, spreadRadius: 1),
                ],
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: EresColors.deep, size: 25),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ERES', style: TextStyle(color: _text, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 2.2)),
                  Text('UNIVERSAL AI ASSISTANT', style: TextStyle(color: _muted, fontSize: 9, letterSpacing: 1.25, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Eslatmalar',
              onPressed: widget.onOpenReminders,
              icon: Icon(Icons.notifications_none_rounded, color: _text),
            ),
            IconButton(
              tooltip: 'Sozlamalar',
              onPressed: widget.onOpenSettings,
              icon: Icon(Icons.tune_rounded, color: _text),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text('ASSALOMU ALAYKUM', style: TextStyle(color: _muted, fontSize: 11, letterSpacing: 1.7, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('Bugun nimani\namalga oshiramiz?', style: TextStyle(color: _text, fontSize: 27, height: 1.12, fontWeight: FontWeight.w800, letterSpacing: -.7)),
        const SizedBox(height: 2),
        Text('ERES sizga yordam berishga tayyor.', style: TextStyle(color: _muted, fontSize: 13)),
        const SizedBox(height: 8),
        const Center(child: _SolarOrb()),
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: 0, bottom: 18),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(
              color: EresColors.iceBlue.withValues(alpha: dark ? .14 : .10),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: EresColors.iceBlue.withValues(alpha: .38)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 7, height: 7, decoration: const BoxDecoration(color: EresColors.success, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text('ERES TAYYOR', style: TextStyle(color: _text, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
            ]),
          ),
        ),
        _CommandCapsule(
          controller: _command,
          onSend: _sendCommand,
          onMic: widget.onOpenChat,
          dark: dark,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: _QuickAction(icon: Icons.mic_none_rounded, label: 'Ovoz', onTap: widget.onOpenChat)),
            const SizedBox(width: 8),
            Expanded(child: _QuickAction(icon: Icons.camera_alt_outlined, label: 'Kamera', onTap: widget.onOpenChat)),
            const SizedBox(width: 8),
            Expanded(child: _QuickAction(icon: Icons.grid_view_rounded, label: 'Modullar', onTap: widget.onOpenControl)),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: Text('ISH MAYDONI', style: TextStyle(color: _text, fontSize: 12, letterSpacing: 1.3, fontWeight: FontWeight.w900))),
            TextButton.icon(
              onPressed: _editDashboard,
              icon: const Icon(Icons.tune_rounded, size: 15),
              label: const Text('Moslash'),
              style: TextButton.styleFrom(foregroundColor: EresColors.iceBlue, visualDensity: VisualDensity.compact),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.48,
          children: [
            if (_visibleModules.contains('chat')) _ModuleCard(icon: Icons.forum_outlined, title: 'AI Chat', detail: 'Suhbat va yordam', accent: EresColors.frost, onTap: widget.onOpenChat),
            if (_visibleModules.contains('control')) _ModuleCard(icon: Icons.phone_android_rounded, title: 'Phone Control', detail: 'Android amallari', accent: const Color(0xFF8BD8FF), onTap: widget.onOpenControl),
            if (_visibleModules.contains('web')) _ModuleCard(icon: Icons.travel_explore_rounded, title: 'Web Intelligence', detail: 'Qidiruv va tahlil', accent: const Color(0xFF73B9D8), onTap: widget.onOpenChat),
            if (_visibleModules.contains('vision')) _ModuleCard(icon: Icons.visibility_outlined, title: 'Vision AI', detail: 'Rasmni tushunish', accent: const Color(0xFFB2DDF4), onTap: widget.onOpenChat),
            if (_visibleModules.contains('tasks')) _ModuleCard(icon: Icons.calendar_month_outlined, title: 'Tasks & Reminders', detail: 'Reja va eslatmalar', accent: const Color(0xFF9BCBE7), onTap: widget.onOpenReminders),
            if (_visibleModules.contains('security')) _ModuleCard(icon: Icons.shield_outlined, title: 'Security', detail: 'Ruxsat va maxfiylik', accent: const Color(0xFF8BD8FF), onTap: widget.onOpenSettings),
          ],
        ),
        const SizedBox(height: 16),
        _StatusPanel(dark: dark, onMemory: widget.onOpenMemory, onSettings: widget.onOpenSettings),
      ],
    );
  }
}

class _CommandCapsule extends StatelessWidget {
  const _CommandCapsule({required this.controller, required this.onSend, required this.onMic, required this.dark});
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onMic;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 5, 7, 5),
          decoration: BoxDecoration(
            color: (dark ? EresColors.surface : Colors.white).withValues(alpha: .68),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: EresColors.iceBlue.withValues(alpha: .34)),
            boxShadow: [BoxShadow(color: EresColors.iceBlue.withValues(alpha: .10), blurRadius: 22, offset: const Offset(0, 7))],
          ),
          child: Row(children: [
        IconButton(onPressed: onMic, icon: const Icon(Icons.mic_none_rounded, color: EresColors.frost)),
        Expanded(child: TextField(
          controller: controller,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => onSend(),
          style: TextStyle(color: dark ? EresColors.frostWhite : EresColors.darkText, fontSize: 13),
          decoration: InputDecoration(
            hintText: 'Buyruq yozing yoki ovoz bering...',
            hintStyle: TextStyle(color: dark ? const Color(0xFF9BB7CA) : const Color(0xFF718DA3), fontSize: 12),
            border: InputBorder.none,
            isDense: true,
          ),
        )),
        IconButton.filled(
          onPressed: onSend,
          style: IconButton.styleFrom(backgroundColor: EresColors.iceBlue, foregroundColor: EresColors.deep),
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
          ]),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).brightness == Brightness.dark ? EresColors.surface : Colors.white,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: EresColors.iceBlue, size: 18),
          const SizedBox(width: 6),
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 11, fontWeight: FontWeight.w700))),
        ]),
      ),
    ),
  );
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({required this.icon, required this.title, required this.detail, required this.accent, required this.onTap});
  final IconData icon;
  final String title;
  final String detail;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: dark ? const Color(0xCC182433) : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: EresColors.iceBlue.withValues(alpha: dark ? .32 : .18)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [accent.withValues(alpha: dark ? .12 : .10), dark ? const Color(0xCC182433) : Colors.white],
            ),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(icon, color: accent, size: 24),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: dark ? EresColors.frostWhite : EresColors.darkText, fontSize: 12, fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: dark ? const Color(0xFF9BB7CA) : const Color(0xFF718DA3), fontSize: 10)),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({required this.dark, required this.onMemory, required this.onSettings});
  final bool dark;
  final VoidCallback onMemory;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? EresColors.frostWhite : EresColors.darkText;
    final muted = dark ? const Color(0xFF9BB7CA) : const Color(0xFF718DA3);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? EresColors.surface : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: EresColors.iceBlue.withValues(alpha: .28)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.monitor_heart_outlined, color: EresColors.iceBlue),
          const SizedBox(width: 9),
          Expanded(child: Text('ERES TIZIM HOLATI', style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: .8))),
          Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: EresColors.iceBlue.withValues(alpha: .15), borderRadius: BorderRadius.circular(20)), child: const Text('LOCAL-FIRST', style: TextStyle(color: EresColors.iceBlue, fontSize: 9, fontWeight: FontWeight.w800))),
        ]),
        const SizedBox(height: 13),
        Row(children: [
          Expanded(child: _StatusItem(icon: Icons.psychology_outlined, title: 'AI provider', value: 'Sozlash kerak', muted: muted, fg: fg)),
          Expanded(child: _StatusItem(icon: Icons.storage_outlined, title: 'Xotira', value: 'Qurilmada', muted: muted, fg: fg)),
        ]),
        const SizedBox(height: 13),
        Row(children: [
          TextButton.icon(onPressed: onMemory, icon: const Icon(Icons.bookmark_border_rounded, size: 16), label: const Text('Xotira')),
          const Spacer(),
          TextButton.icon(onPressed: onSettings, icon: const Icon(Icons.settings_outlined, size: 16), label: const Text('Sozlamalar')),
        ]),
      ]),
    );
  }
}

class _StatusItem extends StatelessWidget {
  const _StatusItem({required this.icon, required this.title, required this.value, required this.muted, required this.fg});
  final IconData icon;
  final String title;
  final String value;
  final Color muted;
  final Color fg;

  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, color: EresColors.iceBlue, size: 19),
    const SizedBox(width: 7),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: TextStyle(color: muted, fontSize: 10)),
      Text(value, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
    ])),
  ]);
}

class _SolarOrb extends StatefulWidget {
  const _SolarOrb();

  @override
  State<_SolarOrb> createState() => _SolarOrbState();
}

class _SolarOrbState extends State<_SolarOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(seconds: 7))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 226,
      height: 218,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value * math.pi * 2;
          return CustomPaint(painter: _OrbPainter(t), child: Center(
            child: Transform.scale(
              scale: 1 + math.sin(t) * .025,
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(colors: [Color(0xFFEAF7FF), EresColors.frost, EresColors.iceBlue, Color(0xFF315D7B)], stops: [0, .28, .68, 1]),
                  boxShadow: [
                    BoxShadow(color: EresColors.iceBlue.withValues(alpha: .38), blurRadius: 35, spreadRadius: 7),
                    BoxShadow(color: EresColors.frost.withValues(alpha: .22), blurRadius: 12, spreadRadius: 1),
                  ],
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: EresColors.deep, size: 34),
              ),
            ),
          ));
        },
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter(this.time);
  final double time;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final ring = Paint()..style = PaintingStyle.stroke;
    for (var i = 0; i < 4; i++) {
      ring
        ..strokeWidth = i == 0 ? 2 : 1
        ..color = EresColors.iceBlue.withValues(alpha: .42 - i * .075);
      canvas.drawOval(Rect.fromCenter(center: c, width: 112 + i * 24, height: 45 + i * 13), ring);
    }
    final glow = Paint()..shader = const RadialGradient(colors: [Color(0x668BD8FF), Color(0x008BD8FF)]).createShader(Rect.fromCircle(center: c, radius: 108));
    canvas.drawCircle(c, 108, glow);
    final dot = Paint()..color = EresColors.frost;
    for (var i = 0; i < 12; i++) {
      final a = time * .38 + i * math.pi * 2 / 12;
      final r = 91 + math.sin(time + i) * 5;
      canvas.drawCircle(c + Offset(math.cos(a) * r, math.sin(a) * r), i % 3 == 0 ? 2.8 : 1.5, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbPainter oldDelegate) => oldDelegate.time != time;
}
