import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_guard.dart';
import '../../../core/layout/summit_responsive.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';

/// Bottom navigation — discover corporate programs, map, registrations, profile.
class SummitShell extends ConsumerWidget {
  const SummitShell({
    super.key,
    required this.currentIndex,
    required this.child,
  });

  final int currentIndex;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        bottom: false,
        minimum: const EdgeInsets.only(top: 8),
        child: SummitResponsiveBody(child: child),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.border)),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                Expanded(
                  child: _NavItem(
                    icon: Icons.explore_outlined,
                    selectedIcon: Icons.explore_rounded,
                    label: 'Discover',
                    selected: currentIndex == 0,
                    onTap: () => context.go('/home'),
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    icon: Icons.map_outlined,
                    selectedIcon: Icons.map_rounded,
                    label: 'Map',
                    selected: currentIndex == 1,
                    onTap: () => context.go('/map'),
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    icon: Icons.badge_outlined,
                    selectedIcon: Icons.badge_rounded,
                    label: 'Passes',
                    selected: currentIndex == 2,
                    onTap: () => withLogin(context, ref, () => context.go('/bookings')),
                  ),
                ),
                Expanded(
                  child: _NavItem(
                    icon: Icons.person_outline_rounded,
                    selectedIcon: Icons.person_rounded,
                    label: 'Profile',
                    selected: currentIndex == 3,
                    onTap: () => withLogin(context, ref, () => context.go('/profile')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.summitPalette;
    final color = selected ? c.accent : c.textMuted;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(selected ? selectedIcon : icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: SummitText.labelFor(c).copyWith(
              color: color,
              fontSize: 10,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}
