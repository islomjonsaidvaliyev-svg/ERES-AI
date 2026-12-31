import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const EresPreviewApp());

class EresPreviewApp extends StatefulWidget {
  const EresPreviewApp({super.key});
  @override
  State<EresPreviewApp> createState() => _EresPreviewAppState();
}

class _EresPreviewAppState extends State<EresPreviewApp> {
  ThemeMode mode = ThemeMode.dark;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'ERES Preview',
    themeMode: mode,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: EresHome(
      isDark: mode == ThemeMode.dark,
      onThemeChanged: (dark) => setState(() => mode = dark ? ThemeMode.dark : ThemeMode.light),
    ),
  );
}

ThemeData _theme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  const blueDark = Color(0xFF69B7FF);
  const blueLight = Color(0xFF145B96);
  final scheme = ColorScheme.fromSeed(
    seedColor: dark ? blueDark : blueLight,
    brightness: brightness,
    surface: dark ? const Color(0xFF121D29) : Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF0B1118) : const Color(0xFFF4F8FC),
    cardTheme: CardThemeData(
      color: dark ? const Color(0xFF121D29) : Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: dark ? const Color(0xFF26394B) : const Color(0xFFD5E0E9)),
      ),
    ),
  );
}

enum OrbState { idle, listening, thinking, speaking, paused, unavailable, error, permission }

extension OrbLabel on OrbState {
  String get label => switch (this) {
    OrbState.idle => 'Tayyor',
    OrbState.listening => 'Tinglayapti',
    OrbState.thinking => 'O‘ylayapti',
    OrbState.speaking => 'Gapiryapti',
    OrbState.paused => 'Pauza',
    OrbState.unavailable => 'Mavjud emas',
    OrbState.error => 'Xatolik',
    OrbState.permission => 'Ruxsat kerak',
  };
  IconData get icon => switch (this) {
    OrbState.idle => Icons.auto_awesome,
    OrbState.listening => Icons.mic,
    OrbState.thinking => Icons.psychology_alt,
    OrbState.speaking => Icons.graphic_eq,
    OrbState.paused => Icons.pause,
    OrbState.unavailable => Icons.cloud_off,
    OrbState.error => Icons.error_outline,
    OrbState.permission => Icons.lock_outline,
  };
}

class EresHome extends StatefulWidget {
  const EresHome({super.key, required this.isDark, required this.onThemeChanged});
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;
  @override
  State<EresHome> createState() => _EresHomeState();
}

class _EresHomeState extends State<EresHome> {
  OrbState state = OrbState.idle;
  bool cloud = false;
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Row(children: [
          Icon(Icons.blur_circular, size: 25),
          SizedBox(width: 9),
          Text('ERES', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2)),
        ]),
        actions: [
          IconButton(
            tooltip: widget.isDark ? 'Light rejim' : 'Dark rejim',
            onPressed: () => widget.onThemeChanged(!widget.isDark),
            icon: Icon(widget.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          final wide = constraints.maxWidth >= 620;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Xush kelibsiz', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 5),
                  Text('Bugun nimani amalga oshiramiz?', style: TextStyle(color: colors.onSurfaceVariant)),
                  const SizedBox(height: 20),
                  _brainCard(context, colors, dark),
                  const SizedBox(height: 18),
                  Center(child: Column(children: [
                    EresOrb(state: state, size: wide ? 206 : 184),
                    const SizedBox(height: 10),
                    Text(state.label, key: const Key('orb-state-label'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('ERES yordam berishga tayyor', style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13)),
                  ])),
                  const SizedBox(height: 18),
                  _stateControls(context),
                  const SizedBox(height: 18),
                  _composer(context),
                  const SizedBox(height: 22),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Ish maydoni', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                    TextButton.icon(onPressed: () {}, icon: const Icon(Icons.add, size: 18), label: const Text('Vidjet')),
                  ]),
                  GridView.count(
                    crossAxisCount: wide ? 2 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: wide ? 2.2 : 1.45,
                    children: const [
                      _WidgetCard(icon: Icons.task_alt, title: 'Vazifalar', value: 'Rejalaringiz'),
                      _WidgetCard(icon: Icons.history, title: 'So‘nggi ishlar', value: 'Hali ma’lumot yo‘q'),
                      _WidgetCard(icon: Icons.memory, title: 'Xotira', value: 'Mahalliy holat'),
                      _WidgetCard(icon: Icons.extension, title: 'Ulangan vositalar', value: 'Sozlanmagan'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  NavigationBar(
                    selectedIndex: selectedTab,
                    onDestinationSelected: (v) => setState(() => selectedTab = v),
                    destinations: const [
                      NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
                      NavigationDestination(icon: Icon(Icons.hub_outlined), label: 'Agentlar'),
                      NavigationDestination(icon: Icon(Icons.work_outline), label: 'Ishlar'),
                      NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Sozlama'),
                    ],
                  ),
                ]),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _brainCard(BuildContext context, ColorScheme colors, bool dark) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.memory, size: 20),
          const SizedBox(width: 8),
          const Expanded(child: Text('Faol miya', style: TextStyle(fontWeight: FontWeight.w700))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(color: colors.primary.withValues(alpha: .12), borderRadius: BorderRadius.circular(30)),
            child: Text(cloud ? 'CLOUD' : 'LOCAL', style: TextStyle(color: colors.primary, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
          ),
        ]),
        const SizedBox(height: 12),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, icon: Icon(Icons.phone_android), label: Text('Local')),
            ButtonSegment(value: true, icon: Icon(Icons.cloud_outlined), label: Text('Cloud')),
          ],
          selected: {cloud},
          onSelectionChanged: (v) => setState(() => cloud = v.first),
        ),
        const SizedBox(height: 8),
        Text(cloud ? 'Cloud tanlandi. Haqiqiy so‘rov yuborishdan oldin ma’lumot uzatilishi tasdiqlanishi kerak.' : 'Mahalliy rejim tanlangan. Mos model ulanmaguncha AI javoblari ishlamaydi.',
          style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant)),
      ]),
    ),
  );

  Widget _stateControls(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 7,
    runSpacing: 7,
    children: OrbState.values.map((s) => ChoiceChip(
      label: Text(s.label),
      selected: state == s,
      onSelected: (_) => setState(() => state = s),
    )).toList(),
  );

  Widget _composer(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(children: [
        const Expanded(child: Text('ERES’ga vazifa bering…', style: TextStyle(color: Colors.grey))),
        IconButton(onPressed: () {}, tooltip: 'Fayl biriktirish', icon: const Icon(Icons.attach_file)),
        IconButton(onPressed: () => setState(() => state = OrbState.permission), tooltip: 'Ovozli kiritish (demo)', icon: const Icon(Icons.mic_none)),
        FilledButton(onPressed: () => setState(() => state = OrbState.thinking), style: FilledButton.styleFrom(shape: const CircleBorder(), padding: const EdgeInsets.all(13)), child: const Icon(Icons.arrow_upward)),
      ]),
    ),
  );
}

class _WidgetCard extends StatelessWidget {
  const _WidgetCard({required this.icon, required this.title, required this.value});
  final IconData icon;
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(13),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary, size: 22),
        const SizedBox(height: 9),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        Text(value, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]),
    ),
  );
}

class EresOrb extends StatefulWidget {
  const EresOrb({super.key, required this.state, this.size = 184});
  final OrbState state;
  final double size;
  @override
  State<EresOrb> createState() => _EresOrbState();
}

class _EresOrbState extends State<EresOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600))..repeat();
  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final active = widget.state == OrbState.idle || widget.state == OrbState.thinking || widget.state == OrbState.listening || widget.state == OrbState.speaking;
    final color = switch (widget.state) {
      OrbState.error => const Color(0xFFFF7777),
      OrbState.permission => const Color(0xFFFFD27A),
      OrbState.unavailable || OrbState.paused => const Color(0xFF8B98A5),
      _ => Theme.of(context).colorScheme.primary,
    };
    return Semantics(
      label: 'ERES orb: ${widget.state.label}',
      image: true,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: TickerMode(
          enabled: !reduced && active,
          child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _OrbPainter(
              phase: reduced || !active ? 0 : _controller.value * math.pi * 2,
              color: color,
              state: widget.state,
              reduced: reduced,
            ),
          ),
          ),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({required this.phase, required this.color, required this.state, required this.reduced});
  final double phase;
  final Color color;
  final OrbState state;
  final bool reduced;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * .31;
    final pulse = state == OrbState.idle && !reduced ? 1 + .018 * math.sin(phase) : 1.0;
    final glow = Paint()..color = color.withValues(alpha: .10)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(c, radius * 1.55 * pulse, glow);
    final ring = Paint()..color = color.withValues(alpha: .30)..style = PaintingStyle.stroke..strokeWidth = 1.5;
    canvas.drawCircle(c, radius * 1.38, ring);
    final arc = Paint()..color = color.withValues(alpha: .85)..style = PaintingStyle.stroke..strokeWidth = 3.2..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: c, radius: radius * 1.38), phase, math.pi * .72, false, arc);
    final core = Paint()..shader = RadialGradient(colors: [color.withValues(alpha: .95), color.withValues(alpha: .28), const Color(0xFF101B27)]).createShader(Rect.fromCircle(center: c, radius: radius));
    canvas.drawCircle(c, radius * pulse, core);
    final border = Paint()..color = color.withValues(alpha: .8)..style = PaintingStyle.stroke..strokeWidth = 1;
    canvas.drawCircle(c, radius * pulse, border);
    final center = TextPainter(
      text: TextSpan(text: String.fromCharCode(_iconCode), style: TextStyle(fontSize: radius * .52, color: Colors.white)),
      textDirection: TextDirection.ltr,
    )..layout();
    center.paint(canvas, c - Offset(center.width / 2, center.height / 2));
  }

  int get _iconCode => switch (state) {
    OrbState.listening => Icons.mic.codePoint,
    OrbState.thinking => Icons.psychology_alt.codePoint,
    OrbState.speaking => Icons.graphic_eq.codePoint,
    OrbState.paused => Icons.pause.codePoint,
    OrbState.unavailable => Icons.cloud_off.codePoint,
    OrbState.error => Icons.error_outline.codePoint,
    OrbState.permission => Icons.lock_outline.codePoint,
    OrbState.idle => Icons.auto_awesome.codePoint,
  };
  @override
  bool shouldRepaint(covariant _OrbPainter old) => old.phase != phase || old.color != color || old.state != state || old.reduced != reduced;
}
