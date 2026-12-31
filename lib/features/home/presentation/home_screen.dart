import 'package:flutter/material.dart';

import '../../../core/motion/eres_motion.dart';
import '../../../core/theme/eres_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.onOpenChat,
    required this.onOpenSettings,
    super.key,
  });

  final VoidCallback onOpenChat;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return CustomScrollView(
      key: const PageStorageKey<String>('eres-home'),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: EresStaggeredColumn(
                  stagger: 0.10,
                  itemDuration: 0.42,
                  children: [
                    _HomeHeader(onOpenSettings: onOpenSettings),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 34),
                        Text(
                          'Xush kelibsiz.',
                          style: theme.textTheme.headlineLarge,
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'Fikrlaringiz va kundalik ishlaringiz uchun\nyagona shaxsiy makon.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 24),
                      child: _CoreHero(),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 30, bottom: 13),
                      child: _SectionHeading(
                        title: 'Tez boshlash',
                        subtitle: 'Birinchi qadamingizni tanlang',
                      ),
                    ),
                    _ChatLaunchCard(onTap: onOpenChat),
                    const Padding(
                      padding: EdgeInsets.only(top: 28, bottom: 13),
                      child: _SectionHeading(
                        title: 'ERES modullari',
                        subtitle: 'Keyingi bosqichlarda faollashtiriladi',
                      ),
                    ),
                    const _ModuleGrid(),
                    Padding(
                      padding: const EdgeInsets.only(top: 22),
                      child: Center(
                        child: Text(
                          'ERES • SHAXSIY YORDAMCHI',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            letterSpacing: 1.25,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.primary.withValues(alpha: 0.18),
                colors.secondary.withValues(alpha: 0.12),
              ],
            ),
            border: Border.all(
              color: colors.primary.withValues(alpha: 0.16),
            ),
          ),
          child: Icon(
            Icons.auto_awesome_rounded,
            color: colors.primary,
            size: 23,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ERES',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.4,
                ),
              ),
              Text(
                'PERSONAL ASSISTANT',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  letterSpacing: 1.35,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: colors.surface,
          shape: CircleBorder(
            side: BorderSide(
              color: colors.outline.withValues(alpha: 0.22),
            ),
          ),
          child: IconButton(
            tooltip: 'Sozlamalar',
            onPressed: onOpenSettings,
            icon: const Icon(Icons.tune_rounded),
            color: colors.onSurface,
            iconSize: 21,
          ),
        ),
      ],
    );
  }
}

class _CoreHero extends StatelessWidget {
  const _CoreHero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: colors.primary.withValues(alpha: dark ? 0.25 : 0.15),
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [
                  Color(0xFF1C3042),
                  Color(0xFF142332),
                  Color(0xFF111B27),
                ]
              : const [
                  Color(0xFFFFFFFF),
                  Color(0xFFEAF5FC),
                  EresPalette.lightLavender,
                ],
          stops: const [0, 0.58, 1],
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: dark ? 0.07 : 0.055),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'ERES CORE',
                style: theme.textTheme.labelLarge?.copyWith(
                  letterSpacing: 1.7,
                  fontWeight: FontWeight.w800,
                  color: colors.primary,
                ),
              ),
              const Spacer(),
              const _StatusPill(),
            ],
          ),
          const SizedBox(height: 10),
          const EresCoreOrb(size: 164),
          const SizedBox(height: 4),
          Text(
            'Tinch holat',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 290),
            child: Text(
              'Hozir mikrofon ham, AI so‘rovi ham faol emas.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: dark ? 0.62 : 0.82),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: colors.outline.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 14,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  'Mikrofon o‘chiq',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primary,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'IDLE',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChatLaunchCard extends StatelessWidget {
  const _ChatLaunchCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return EresPressScale(
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Ink(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.chat_rounded,
                    color: colors.primary,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('AI Chat', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 3),
                      Text(
                        'Yangi suhbat oynasini ochish',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_rounded, color: colors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModuleGrid extends StatelessWidget {
  const _ModuleGrid();

  @override
  Widget build(BuildContext context) {
    final modules = const [
      _ModuleData(
        icon: Icons.visibility_outlined,
        title: 'Vision',
        subtitle: 'Rasm va kamera',
      ),
      _ModuleData(
        icon: Icons.memory_rounded,
        title: 'Memory',
        subtitle: 'Shaxsiy xotira',
      ),
      _ModuleData(
        icon: Icons.graphic_eq_rounded,
        title: 'Voice',
        subtitle: 'Ovoz boshqaruvi',
      ),
      _ModuleData(
        icon: Icons.dashboard_customize_outlined,
        title: 'Workspace',
        subtitle: 'Vazifa va vositalar',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = 10.0;
        final itemWidth = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final module in modules)
              SizedBox(
                width: itemWidth,
                child: _ModulePreview(module: module),
              ),
          ],
        );
      },
    );
  }
}

class _ModuleData {
  const _ModuleData({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;
}

class _ModulePreview extends StatelessWidget {
  const _ModulePreview({required this.module});

  final _ModuleData module;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 112),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: colors.outline.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(module.icon, size: 21, color: colors.secondary),
          const SizedBox(height: 10),
          Text(module.title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 3),
          Text(
            module.subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Keyingi bosqich',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
