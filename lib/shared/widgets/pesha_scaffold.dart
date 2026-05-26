import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/responsive_utils.dart';

/// Premium responsive scaffold for the Pesha application.
///
/// Adapts navigation based on screen size:
/// - Mobile: Bottom navigation bar
/// - Tablet: Compact navigation rail
/// - Desktop: Extended navigation rail with labels
class PeshaScaffold extends StatelessWidget {
  const PeshaScaffold({
    super.key,
    required this.child,
  });

  /// The main content area.
  final Widget child;

  /// Navigation items configuration.
  static const List<_NavItem> _navItems = [
    _NavItem(
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard,
      label: 'Dashboard',
      path: RouteNames.dashboardPath,
    ),
    _NavItem(
      icon: Icons.verified_outlined,
      activeIcon: Icons.verified,
      label: 'Compliance',
      path: RouteNames.compliancePath,
    ),
    _NavItem(
      icon: Icons.business_center_outlined,
      activeIcon: Icons.business_center,
      label: 'Services',
      path: RouteNames.servicesPath,
    ),
    _NavItem(
      icon: Icons.folder_outlined,
      activeIcon: Icons.folder,
      label: 'Documents',
      path: RouteNames.documentsPath,
    ),
    _NavItem(
      icon: Icons.chat_outlined,
      activeIcon: Icons.chat,
      label: 'Chat',
      path: RouteNames.chatPath,
    ),
    _NavItem(
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long,
      label: 'Billing',
      path: RouteNames.billingPath,
    ),
  ];

  int _getCurrentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    for (var i = 0; i < _navItems.length; i++) {
      if (location.startsWith(_navItems[i].path)) return i;
    }
    return 0;
  }

  void _onItemTapped(BuildContext context, int index) {
    context.go(_navItems[index].path);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _getCurrentIndex(context);

    if (ResponsiveUtils.isMobile(context)) {
      return _MobileLayout(
        currentIndex: currentIndex,
        onItemTapped: (index) => _onItemTapped(context, index),
        child: child,
      );
    }

    return _DesktopTabletLayout(
      currentIndex: currentIndex,
      isExtended: ResponsiveUtils.isDesktop(context),
      onItemTapped: (index) => _onItemTapped(context, index),
      child: child,
    );
  }
}

/// Mobile layout with bottom navigation bar.
class _MobileLayout extends StatelessWidget {
  const _MobileLayout({
    required this.currentIndex,
    required this.onItemTapped,
    required this.child,
  });

  final int currentIndex;
  final ValueChanged<int> onItemTapped;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outline,
              width: 0.5,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: onItemTapped,
          items: PeshaScaffold._navItems
              .map(
                (item) => BottomNavigationBarItem(
                  icon: Icon(item.icon),
                  activeIcon: Icon(item.activeIcon),
                  label: item.label,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

/// Desktop/Tablet layout with navigation rail.
class _DesktopTabletLayout extends StatelessWidget {
  const _DesktopTabletLayout({
    required this.currentIndex,
    required this.isExtended,
    required this.onItemTapped,
    required this.child,
  });

  final int currentIndex;
  final bool isExtended;
  final ValueChanged<int> onItemTapped;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Row(
        children: [
          // Navigation Rail
          Container(
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.premiumOffWhite,
              border: Border(
                right: BorderSide(
                  color: Theme.of(context).colorScheme.outline,
                  width: 0.5,
                ),
              ),
            ),
            child: NavigationRail(
              extended: isExtended,
              selectedIndex: currentIndex,
              onDestinationSelected: onItemTapped,
              minWidth: 72,
              minExtendedWidth: 220,
              leading: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.lg,
                ),
                child: isExtended
                    ? Text(
                        'Pesha',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              color: AppColors.softGold,
                              fontWeight: FontWeight.w700,
                            ),
                      )
                    : const Icon(
                        Icons.hexagon,
                        color: AppColors.softGold,
                        size: 32,
                      ),
              ),
              destinations: PeshaScaffold._navItems
                  .map(
                    (item) => NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.activeIcon),
                      label: Text(item.label),
                    ),
                  )
                  .toList(),
            ),
          ),
          // Content Area
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Navigation item data class.
class _NavItem {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.path,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String path;
}
