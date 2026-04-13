import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ShellScaffold extends StatelessWidget {
  final Widget child;
  const ShellScaffold({super.key, required this.child});

  static const _tabs = [
    (
      icon: Icons.play_circle_outline,
      activeIcon: Icons.play_circle,
      label: 'Feed',
      path: '/feed'
    ),
    (
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view,
      label: 'Gallery',
      path: '/gallery'
    ),
    (
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore,
      label: 'Explore',
      path: '/explore'
    ),
    (
      icon: Icons.bookmark_border,
      activeIcon: Icons.bookmark,
      label: 'Saved',
      path: '/bookmarks'
    ),
    (
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings,
      label: 'Settings',
      path: '/settings'
    ),
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    for (int i = 0; i < _tabs.length; i++) {
      if (location.startsWith(_tabs[i].path)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final idx = _currentIndex(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        backgroundColor: isDark ? Colors.black : Colors.white,
        indicatorColor: const Color(0xFFFF2D55).withOpacity(0.15),
        onDestinationSelected: (i) => context.go(_tabs[i].path),
        destinations: _tabs
            .map((t) => NavigationDestination(
                  icon: Icon(t.icon),
                  selectedIcon:
                      Icon(t.activeIcon, color: const Color(0xFFFF2D55)),
                  label: t.label,
                ))
            .toList(),
      ),
    );
  }
}
