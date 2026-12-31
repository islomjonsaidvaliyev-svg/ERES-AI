import 'package:flutter/material.dart';

import '../../../core/motion/eres_motion.dart';
import '../../home/presentation/home_screen.dart';

class EresShell extends StatefulWidget {
  const EresShell({super.key});

  @override
  State<EresShell> createState() => _EresShellState();
}

class _EresShellState extends State<EresShell> {
  int _selectedIndex = 0;

  static const _destinations = <_Destination>[
    _Destination('Home', Icons.home_rounded, Icons.home_outlined),
    _Destination('Chat', Icons.chat_bubble_rounded, Icons.chat_bubble_outline),
    _Destination('Core', Icons.blur_on_rounded, Icons.blur_on_outlined),
    _Destination(
        'Workspace', Icons.grid_view_rounded, Icons.grid_view_outlined),
    _Destination('Settings', Icons.settings_rounded, Icons.settings_outlined),
  ];

  void _select(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(
        onOpenChat: () => _select(1),
        onOpenSettings: () => _select(4),
      ),
      const _ModulePlaceholder(
        title: 'Chat',
        description: 'AI Brain moduli keyingi bosqichda ulanadi.',
        icon: Icons.chat_bubble_outline_rounded,
      ),
      const _ModulePlaceholder(
        title: 'ERES Core',
        description:
            'Core holatlari va ovoz boshqaruvi alohida bosqichda quriladi.',
        icon: Icons.blur_on_rounded,
      ),
      const _ModulePlaceholder(
        title: 'Workspace',
        description:
            'Vazifalar, xotira va fayllar keyingi bosqichlarda ulanadi.',
        icon: Icons.grid_view_rounded,
      ),
      const _ModulePlaceholder(
        title: 'Settings',
        description: 'Ilova sozlamalari keyingi bosqichda quriladi.',
        icon: Icons.settings_outlined,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 700;
        final reduceMotion = MediaQuery.of(context).disableAnimations;
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                if (wide)
                  NavigationRail(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _select,
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (final item in _destinations)
                        NavigationRailDestination(
                          icon: Icon(item.unselectedIcon),
                          selectedIcon: Icon(item.selectedIcon),
                          label: Text(item.label),
                        ),
                    ],
                  ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration:
                        reduceMotion ? Duration.zero : EresMotion.standard,
                    reverseDuration:
                        reduceMotion ? Duration.zero : EresMotion.micro,
                    switchInCurve: EresMotion.enterCurve,
                    switchOutCurve: EresMotion.exitCurve,
                    transitionBuilder: (child, animation) {
                      final slide = Tween<Offset>(
                        begin:
                            reduceMotion ? Offset.zero : EresMotion.pageOffset,
                        end: Offset.zero,
                      ).animate(animation);
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: slide,
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<int>(_selectedIndex),
                      child: pages[_selectedIndex],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _select,
                  destinations: [
                    for (final item in _destinations)
                      NavigationDestination(
                        icon: Icon(item.unselectedIcon),
                        selectedIcon: Icon(item.selectedIcon),
                        label: item.label,
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _Destination {
  const _Destination(this.label, this.selectedIcon, this.unselectedIcon);

  final String label;
  final IconData selectedIcon;
  final IconData unselectedIcon;
}

class _ModulePlaceholder extends StatelessWidget {
  const _ModulePlaceholder({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: colors.primary),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
