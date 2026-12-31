import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'features/chat/ai_chat_page.dart';
import 'features/control/app_control_page.dart';
import 'features/memory/memory_page.dart';
import 'features/vision/vision_page.dart';
import 'features/voice/background_voice_card.dart';
import 'features/planner/daily_planner_page.dart';
import 'features/focus/focus_timer_page.dart';
import 'features/tools/quick_tools_page.dart';
import 'features/productivity/productivity_hub_page.dart';
import 'features/settings/provider_settings_page.dart';
import 'core/services/local_reminder_service.dart';
import 'core/theme/eres_colors.dart';
import 'core/theme/eres_theme.dart';
import 'core/motion/eres_motion.dart';
import 'core/motion/eres_core_visual.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await LocalReminderService.instance.initialize();
  } catch (_) {
    // Reminder setup is retried when the user first creates a reminder.
  }
  runApp(const EresApp());
}

const Color ink = EresColors.pureWhite;
const Color muted = EresColors.mutedGray;
const Color blue = EresColors.electricViolet;
const Color pale = EresColors.obsidianBlack;

class EresApp extends StatelessWidget {
  const EresApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ERES AI',
      theme: EresTheme.dark,
      home: const EresShell(),
    );
  }
}

class EresShell extends StatefulWidget {
  const EresShell({super.key});

  @override
  State<EresShell> createState() => _EresShellState();
}

class _EresShellState extends State<EresShell> {
  int selected = 0;
  EresCoreState _coreState = EresCoreState.idle;

  void _setCoreState(EresCoreState next) {
    if (!mounted || _coreState == next) return;
    setState(() => _coreState = next);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        coreState: _coreState,
        onCoreStateChanged: _setCoreState,
        onOpenChat: () => setState(() => selected = 1),
        onOpenReminders: () => _showPendingReminders(context),
        onOpenSettings: () => setState(() => selected = 4),
        onOpenControl: () => setState(() => selected = 2),
        onOpenMemory: () => setState(() => selected = 3),
      ),
      AiChatPage(onCoreStateChanged: _setCoreState),
      const AppControlPage(),
      const MemoryPage(),
      const ProviderSettingsPage(),
    ];
    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: EresMotion.duration(context, EresMotion.page),
          transitionBuilder: eresMotionTransition,
          child: KeyedSubtree(
            key: ValueKey(selected),
            child: pages[selected],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 72,
        selectedIndex: selected,
        backgroundColor: EresColors.charcoalSurface,
        indicatorColor: EresColors.deepIndigoViolet,
        onDestinationSelected: (value) => setState(() => selected = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.forum_outlined), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.phone_android_rounded), label: 'Control'),
          NavigationDestination(icon: Icon(Icons.bubble_chart_outlined), label: 'Memory'),
          NavigationDestination(icon: Icon(Icons.tune_rounded), label: 'Settings'),
        ],
      ),
    );
  }
}

Future<void> _showPendingReminders(BuildContext context) async {
  try {
    final reminders = await LocalReminderService.instance.pending();
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('ERES eslatmalari'),
          content: reminders.isEmpty
              ? const Text('Hozircha rejalashtirilgan eslatma yo‘q.')
              : SizedBox(
                  width: double.maxFinite,
                  child: ListView(
                    shrinkWrap: true,
                    children: reminders.map((reminder) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(reminder.title ?? 'ERES eslatmasi'),
                        subtitle: Text(reminder.body ?? ''),
                        trailing: IconButton(
                          tooltip: 'Eslatmani bekor qilish',
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () async {
                            await LocalReminderService.instance.cancel(reminder.id);
                            if (!dialogContext.mounted) return;
                            setDialogState(() {
                              reminders.removeWhere((item) => item.id == reminder.id);
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Yopish'),
            ),
          ],
        ),
      ),
    );
  } catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Eslatmalarni yuklab bo‘lmadi: $error')),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.coreState,
    required this.onCoreStateChanged,
    required this.onOpenChat,
    required this.onOpenReminders,
    required this.onOpenSettings,
    required this.onOpenControl,
    required this.onOpenMemory,
  });

  final EresCoreState coreState;
  final ValueChanged<EresCoreState> onCoreStateChanged;
  final VoidCallback onOpenChat;
  final VoidCallback onOpenReminders;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenControl;
  final VoidCallback onOpenMemory;

  void _openPlanner(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DailyPlannerPage()));
  }

  void _openFocus(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FocusTimerPage()));
  }

  void _openProductivity(BuildContext context) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ProductivityHubPage()));

  void _openTools(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QuickToolsPage()));
  }

  void _openVision(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const VisionPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coreLabel = switch (coreState) {
      EresCoreState.idle => 'TAYYOR',
      EresCoreState.listening => 'TINGLAYAPTI',
      EresCoreState.thinking => 'FIKRLAYAPTI',
      EresCoreState.working => 'BAJARYAPTI',
      EresCoreState.success => 'BAJARILDI',
      EresCoreState.error => 'XATOLIK',
      EresCoreState.paused => 'PAUZA',
    };
    final coreColor = switch (coreState) {
      EresCoreState.error => EresColors.coralRed,
      EresCoreState.paused => EresColors.mutedGray,
      EresCoreState.success || EresCoreState.idle => EresColors.success,
      EresCoreState.listening || EresCoreState.thinking || EresCoreState.working => EresColors.electricViolet,
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      children: [
        Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [EresColors.deepIndigoViolet, EresColors.electricViolet],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: softShadow,
            ),
            child: const Icon(Icons.auto_awesome_rounded, color: EresColors.pureWhite),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ERES', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2.4, color: ink)),
                Text('PERSONAL AI COMPANION', style: TextStyle(fontSize: 9, letterSpacing: 1.4, color: muted)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Eslatmalar',
            onPressed: onOpenReminders,
            icon: const Icon(Icons.notifications_none_rounded, color: ink),
          ),
        ]),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [EresColors.charcoalSurface, EresColors.elevatedSurface, EresColors.subtleViolet],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: EresColors.slateBorder, width: 1.2),
            boxShadow: softShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('SALOM!', style: TextStyle(color: EresColors.mutedGray, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              const Text('Nima yordam kerak?', style: TextStyle(color: ink, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -.6)),
              const SizedBox(height: 2),
              const Text('ERES sizning buyruqlaringizni kutmoqda.', style: TextStyle(color: muted, fontSize: 12)),
              Center(
                child: EresCoreVisual(
                  state: coreState,
                  fallback: const EresOrb(),
                ),
              ),
              Center(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                  decoration: BoxDecoration(
                    color: EresColors.elevatedSurface,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: EresColors.slateBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      EresStatusPulse(color: coreColor, size: 7),
                      const SizedBox(width: 7),
                      Text(coreLabel, style: const TextStyle(fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w800, color: ink)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        BackgroundVoiceCard(onCoreStateChanged: onCoreStateChanged),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(child: Text('TEZKOR FUNKSIYALAR', style: TextStyle(fontSize: 13, letterSpacing: 1.1, fontWeight: FontWeight.w900, color: ink))),
            Text('8 TA MODUL', style: TextStyle(fontSize: 9, letterSpacing: .8, color: blue, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: ActionTile(icon: Icons.visibility_rounded, title: 'Vision AI', subtitle: 'Rasmni tahlil qilish', onTap: () => _openVision(context))),
            const SizedBox(width: 11),
            Expanded(child: ActionTile(icon: Icons.apps_rounded, title: 'Ilovalar', subtitle: 'Android ilovalarini ochish', onTap: onOpenControl)),
          ],
        ),
        const SizedBox(height: 11),
        Row(
          children: [
            Expanded(child: ActionTile(icon: Icons.memory_rounded, title: 'Xotira', subtitle: 'Eslatmalar va timeline', onTap: onOpenMemory)),
            const SizedBox(width: 11),
            Expanded(child: ActionTile(icon: Icons.notifications_active_rounded, title: 'Eslatmalar', subtitle: 'Mahalliy bildirishnomalar', onTap: onOpenReminders)),
          ],
        ),
        const SizedBox(height: 11),
        ActionTile(icon: Icons.forum_rounded, title: 'AI Chat', subtitle: 'ERES bilan suhbatni boshlash', onTap: onOpenChat),
        const SizedBox(height: 22),
        const Text('KUNLIK YORDAMCHILAR', style: TextStyle(fontSize: 13, letterSpacing: 1.1, fontWeight: FontWeight.w900, color: ink)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: ActionTile(icon: Icons.event_note_rounded, title: 'Daily Planner', subtitle: 'Kunlik vazifalar', onTap: () => _openPlanner(context))),
          const SizedBox(width: 11),
          Expanded(child: ActionTile(icon: Icons.timer_rounded, title: 'Focus Timer', subtitle: 'Diqqat va tanaffus', onTap: () => _openFocus(context))),
        ]),
        const SizedBox(height: 11),
        ActionTile(icon: Icons.calculate_rounded, title: 'Quick Tools', subtitle: 'Kalkulyator va hisob-kitob', onTap: () => _openTools(context)),
        const SizedBox(height: 11),
        ActionTile(icon: Icons.bolt_rounded, title: 'ERES Productivity', subtitle: 'Clipboard, Notes, Voice, Routines va boshqalar', onTap: () => _openProductivity(context)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .9),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE2EAF5)),
          ),
          child: const Row(
            children: [
              Icon(Icons.shield_moon_rounded, color: blue, size: 25),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Maxfiylik birinchi o‘rinda', style: TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 13)),
                    SizedBox(height: 4),
                    Text('Fon ovoz faqat o‘zingiz yoqqaningizda ishlaydi. Uni bildirishnomadan to‘xtatishingiz mumkin.', style: TextStyle(color: muted, fontSize: 11, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onOpenSettings,
            icon: const Icon(Icons.settings_rounded, size: 16),
            label: const Text('Sozlamalar'),
          ),
        ),
      ],
    );
  }
}


class EresAvatar extends StatefulWidget {
  const EresAvatar({super.key});

  @override
  State<EresAvatar> createState() => _EresAvatarState();
}

class _EresAvatarState extends State<EresAvatar> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  )..repeat();

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 270,
      height: 280,
      child: AnimatedBuilder(
        animation: _motion,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, math.sin(_motion.value * math.pi * 2) * 4),
          child: CustomPaint(
            painter: _CartoonAvatarPainter(_motion.value),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _CartoonAvatarPainter extends CustomPainter {
  _CartoonAvatarPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final blink = (math.sin(progress * math.pi * 2 * 1.7) > .985) ? .12 : 1.0;
    final shadow = Paint()..color = const Color(0x1F397FA9);
    canvas.drawOval(Rect.fromCenter(center: Offset(c.dx, size.height - 16), width: 150, height: 18), shadow);

    final glow = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFEAF8FF), Color(0x00B8E2F8)],
      ).createShader(Rect.fromCircle(center: c, radius: 128));
    canvas.drawCircle(c, 126, glow);

    final body = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFB9E2F7), Color(0xFF4E9BCB)],
      ).createShader(Rect.fromCenter(center: Offset(c.dx, c.dy + 78), width: 166, height: 115));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(c.dx, c.dy + 85), width: 166, height: 112),
        const Radius.circular(58),
      ),
      body,
    );

    final neck = Paint()..color = const Color(0xFFFFD8C8);
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(c.dx, c.dy + 29), width: 35, height: 43),
      const Radius.circular(12),
    ), neck);

    final hair = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF344B70), Color(0xFF172B3A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: c, radius: 100));
    canvas.drawOval(Rect.fromCenter(center: Offset(c.dx, c.dy - 15), width: 126, height: 145), hair);

    final face = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFE7D9), Color(0xFFF5C9B7)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCenter(center: Offset(c.dx, c.dy - 5), width: 92, height: 112));
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(c.dx, c.dy - 5), width: 92, height: 112),
      const Radius.circular(42),
    ), face);

    final bangs = Path()
      ..moveTo(c.dx - 57, c.dy - 35)
      ..quadraticBezierTo(c.dx - 44, c.dy - 108, c.dx + 5, c.dy - 88)
      ..quadraticBezierTo(c.dx + 56, c.dy - 82, c.dx + 53, c.dy - 31)
      ..quadraticBezierTo(c.dx + 26, c.dy - 59, c.dx + 6, c.dy - 47)
      ..quadraticBezierTo(c.dx - 16, c.dy - 65, c.dx - 34, c.dy - 36)
      ..close();
    canvas.drawPath(bangs, hair);

    final eye = Paint()..color = const Color(0xFF25394D);
    for (final x in [-20.0, 20.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(c.dx + x, c.dy - 3), width: 7, height: 13 * blink),
          const Radius.circular(5),
        ),
        eye,
      );
      canvas.drawCircle(Offset(c.dx + x - 1, c.dy - 6), 1.7, Paint()..color = Colors.white);
    }
    canvas.drawCircle(Offset(c.dx - 33, c.dy + 14), 7, Paint()..color = const Color(0x33E98F91));
    canvas.drawCircle(Offset(c.dx + 33, c.dy + 14), 7, Paint()..color = const Color(0x33E98F91));
    final smile = Paint()
      ..color = const Color(0xFFB66E72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final mouth = Path()
      ..moveTo(c.dx - 7, c.dy + 23)
      ..quadraticBezierTo(c.dx, c.dy + 29, c.dx + 7, c.dy + 23);
    canvas.drawPath(mouth, smile);

    final shine = Paint()..color = Colors.white.withValues(alpha: .5);
    canvas.drawCircle(Offset(c.dx - 49, c.dy - 45), 4, shine);
    canvas.drawCircle(Offset(c.dx + 50, c.dy + 51), 3, shine);
  }

  @override
  bool shouldRepaint(covariant _CartoonAvatarPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class EresOrb extends StatefulWidget {
  const EresOrb({super.key});

  @override
  State<EresOrb> createState() => _EresOrbState();
}

class _EresOrbState extends State<EresOrb> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  );

  void _syncMotion() {
    if (EresMotion.reduced(context)) {
      if (controller.isAnimating) controller.stop();
      controller.value = 0;
    } else if (!controller.isAnimating) {
      controller.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 270,
      height: 270,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          final t = controller.value * math.pi * 2;
          final scale = 1 + math.sin(t) * .025;
          return Transform.scale(
            scale: scale,
            child: CustomPaint(
              painter: OrbPainter(t),
              child: Center(
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [Color(0xFFFFFFFF), EresColors.electricViolet, EresColors.deepIndigoViolet],
                      stops: [0, .48, 1],
                    ),
                    boxShadow: [
                      BoxShadow(color: blue.withValues(alpha: .25), blurRadius: 38, spreadRadius: 5),
                      const BoxShadow(color: Color(0x339B30FF), blurRadius: 12, spreadRadius: -2),
                    ],
                  ),
                  child: const Icon(Icons.auto_awesome_rounded, size: 37, color: EresColors.pureWhite),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class OrbPainter extends CustomPainter {
  OrbPainter(this.time);
  final double time;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..style = PaintingStyle.stroke;
    for (var i = 0; i < 4; i++) {
      final radius = 75.0 + i * 19;
      paint
        ..strokeWidth = i == 0 ? 1.5 : 1
        ..color = blue.withValues(alpha: .22 - i * .035);
      canvas.drawCircle(center, radius + math.sin(time + i) * 3, paint);
    }
    final dotPaint = Paint()..color = EresColors.electricViolet;
    for (var i = 0; i < 9; i++) {
      final angle = time * .35 + i * math.pi * 2 / 9;
      final radius = 112.0 + math.sin(time + i) * 5;
      final point = center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      canvas.drawCircle(point, i % 3 == 0 ? 3 : 1.8, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant OrbPainter oldDelegate) => oldDelegate.time != time;
}

class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EresReveal(
      child: EresPressable(
        onTap: onTap,
        semanticLabel: '$title. $subtitle',
        borderRadius: BorderRadius.circular(19),
        child: Material(
          color: EresColors.charcoalSurface,
          borderRadius: BorderRadius.circular(19),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: EresColors.slateBorder),
              boxShadow: softShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: blue, size: 23),
                const SizedBox(height: 13),
                Text(title, style: const TextStyle(color: ink, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final controller = TextEditingController();
  final messages = <String>['Hello! I am ERES. My interface is ready; connect an AI provider to enable intelligent replies.'];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void send() {
    final value = controller.text.trim();
    if (value.isEmpty) return;
    setState(() {
      messages.add(value);
      controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const PageHeader(title: 'Chat', subtitle: 'A space for your thoughts'),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: messages.length,
            itemBuilder: (context, index) => Align(
              alignment: index == 0 ? Alignment.centerLeft : Alignment.centerRight,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: index == 0 ? EresColors.charcoalSurface : EresColors.subtleViolet,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(messages[index], style: const TextStyle(color: ink, height: 1.45)),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onSubmitted: (_) => send(),
                  decoration: InputDecoration(
                    hintText: 'Message ERES...',
                    filled: true,
                    fillColor: EresColors.charcoalSurface,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              IconButton.filled(
                onPressed: send,
                style: IconButton.styleFrom(backgroundColor: blue, foregroundColor: Colors.white, minimumSize: const Size(52, 52)),
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AgentsPage extends StatelessWidget {
  const AgentsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: const [
        PageHeader(title: 'Agents', subtitle: 'Your specialized assistants'),
        SizedBox(height: 20),
        AgentTile(icon: Icons.code_rounded, title: 'Developer', detail: 'Code and technical tasks', status: 'Setup required'),
        AgentTile(icon: Icons.search_rounded, title: 'Researcher', detail: 'Research and summarize information', status: 'Setup required'),
        AgentTile(icon: Icons.calendar_month_rounded, title: 'Planner', detail: 'Organize tasks and routines', status: 'Local preview'),
      ],
    );
  }
}

class AgentTile extends StatelessWidget {
  const AgentTile({super.key, required this.icon, required this.title, required this.detail, required this.status});
  final IconData icon;
  final String title;
  final String detail;
  final String status;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(color: EresColors.charcoalSurface, borderRadius: BorderRadius.circular(20), border: Border.all(color: EresColors.slateBorder)),
      child: Row(
        children: [
          Container(width: 46, height: 46, decoration: BoxDecoration(color: EresColors.subtleViolet, borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: blue)),
          const SizedBox(width: 13),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: ink)),
            const SizedBox(height: 4),
            Text(detail, style: const TextStyle(color: muted, fontSize: 11)),
            const SizedBox(height: 7),
            Text(status.toUpperCase(), style: const TextStyle(color: blue, fontSize: 9, letterSpacing: 1.1, fontWeight: FontWeight.w700)),
          ])),
          const Icon(Icons.chevron_right_rounded, color: muted),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: const [
        PageHeader(title: 'Settings', subtitle: 'Make ERES work your way'),
        SizedBox(height: 20),
        SettingTile(icon: Icons.psychology_outlined, title: 'AI provider', subtitle: 'Not connected'),
        SettingTile(icon: Icons.memory_outlined, title: 'Memory', subtitle: 'Local storage setup pending'),
        SettingTile(icon: Icons.mic_none_rounded, title: 'Voice', subtitle: 'Permissions and speech setup pending'),
        SettingTile(icon: Icons.palette_outlined, title: 'Appearance', subtitle: 'Obsidian Violet'),
        SettingTile(icon: Icons.shield_outlined, title: 'Privacy & security', subtitle: 'Review permissions and data'),
        SettingTile(icon: Icons.info_outline_rounded, title: 'About ERES', subtitle: 'Version 0.1.0'),
      ],
    );
  }
}

class SettingTile extends StatelessWidget {
  const SettingTile({super.key, required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      leading: Icon(icon, color: blue),
      title: Text(title, style: const TextStyle(color: ink, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
      trailing: const Icon(Icons.chevron_right_rounded, color: muted),
      tileColor: EresColors.charcoalSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      minLeadingWidth: 28,
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: ink)),
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(color: muted, fontSize: 13)),
      ]),
    );
  }
}

const softShadow = [
  BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 7)),
];
