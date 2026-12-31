import 'package:flutter/material.dart';

import '../../../core/theme/eres_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.onOpenChat, super.key});

  final VoidCallback onOpenChat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return CustomScrollView(
      key: const PageStorageKey<String>('eres-home'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(
              [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.auto_awesome_rounded,
                          color: colors.primary),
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
                              letterSpacing: 2.2,
                            ),
                          ),
                          Text(
                            'PERSONAL ASSISTANT',
                            style: theme.textTheme.labelSmall?.copyWith(
                              letterSpacing: 1.5,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sozlamalar',
                      onPressed: null,
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  'Salom.',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Bugun nimadan boshlaymiz?',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 22),
                _CorePanel(onOpenChat: onOpenChat),
                const SizedBox(height: 28),
                Text(
                  'ERES WORKSPACE',
                  style: theme.textTheme.labelLarge?.copyWith(
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                _WorkspaceRow(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'AI Chat',
                  subtitle: 'Suhbat va fikrlarni bir joyda jamlash',
                  trailing: Icons.arrow_forward_rounded,
                  onTap: onOpenChat,
                ),
                const SizedBox(height: 10),
                const _WorkspaceRow(
                  icon: Icons.memory_rounded,
                  title: 'Memory',
                  subtitle: 'Keyingi bosqichda ulanadi',
                  trailing: Icons.lock_clock_outlined,
                ),
                const SizedBox(height: 10),
                const _WorkspaceRow(
                  icon: Icons.graphic_eq_rounded,
                  title: 'Voice Studio',
                  subtitle: 'Keyingi bosqichda ulanadi',
                  trailing: Icons.lock_clock_outlined,
                ),
                const SizedBox(height: 22),
                Text(
                  'Yangi ERES arxitekturasi bosqichma-bosqich qurilmoqda.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CorePanel extends StatelessWidget {
  const _CorePanel({required this.onOpenChat});

  final VoidCallback onOpenChat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.outline.withValues(alpha: 0.24)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF1D3042), Color(0xFF111D2A)]
              : const [Color(0xFFFFFFFF), Color(0xFFE7F3FB)],
        ),
      ),
      child: Column(
        children: [
          const _CoreOrb(),
          const SizedBox(height: 18),
          Text(
            'ERES CORE',
            style: theme.textTheme.labelLarge?.copyWith(
              letterSpacing: 2.0,
              fontWeight: FontWeight.w800,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Tinch holat',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Ovoz yoki AI jarayoni hozir faol emas.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onOpenChat,
              icon: const Icon(Icons.chat_rounded),
              label: const Text('Suhbatni boshlash'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoreOrb extends StatelessWidget {
  const _CoreOrb();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'ERES Core, tinch holatdagi vizual belgi',
      child: Container(
        width: 132,
        height: 132,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            center: Alignment(-0.28, -0.35),
            radius: 0.9,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFB8E8FF),
              Color(0xFF5CA9D4),
              Color(0xFF1C4C70),
            ],
            stops: [0, 0.28, 0.68, 1],
          ),
          boxShadow: [
            BoxShadow(
              color: EresPalette.blue.withValues(alpha: 0.22),
              blurRadius: 30,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.42),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.72),
                width: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkspaceRow extends StatelessWidget {
  const _WorkspaceRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final IconData trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colors.outline.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: colors.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(trailing, size: 19, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
