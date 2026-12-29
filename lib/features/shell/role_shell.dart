import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../admin/presentation/providers/admin_provider.dart';
import '../bookings/domain/entities/booking.dart';
import '../bookings/presentation/providers/booking_provider.dart';

/// One tab of a role's bottom navigation bar.
class ShellTab {
  const ShellTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Optional number shown on the icon (e.g. new requests).
  final int Function(BuildContext context)? badgeCount;
}

/// Bottom navigation around a [StatefulNavigationShell].
///
/// Used by the customer, provider and admin areas; only [tabs] differ.
class RoleShell extends StatelessWidget {
  const RoleShell({super.key, required this.shell, required this.tabs});

  final StatefulNavigationShell shell;
  final List<ShellTab> tabs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFE9EAF2))),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (index) => shell.goBranch(
            index,
            // Tapping the active tab returns to its first screen.
            initialLocation: index == shell.currentIndex,
          ),
          destinations: [
            for (final tab in tabs)
              NavigationDestination(
                icon: _BadgedIcon(tab.icon, count: tab.badgeCount?.call(context)),
                selectedIcon:
                    _BadgedIcon(tab.selectedIcon, count: tab.badgeCount?.call(context)),
                label: tab.label,
              ),
          ],
        ),
      ),
    );
  }
}

class _BadgedIcon extends StatelessWidget {
  const _BadgedIcon(this.icon, {this.count});

  final IconData icon;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final value = count ?? 0;
    return Badge(
      isLabelVisible: value > 0,
      label: Text(value > 9 ? '9+' : '$value'),
      backgroundColor: const Color(0xFFFF7A50),
      child: Icon(icon),
    );
  }
}

// Badge counters. They watch the providers so the numbers update live.
int _pendingRequests(BuildContext context) =>
    context.watch<BookingProvider>().count(BookingStatus.pending);

int _pendingProviders(BuildContext context) =>
    context.watch<AdminProvider>().pendingProviders.length;

/// Tabs for each role.
abstract final class ShellTabs {
  static const customer = [
    ShellTab(label: 'Home', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
    ShellTab(label: 'Explore', icon: Icons.explore_outlined, selectedIcon: Icons.explore_rounded),
    ShellTab(
      label: 'Bookings',
      icon: Icons.event_note_outlined,
      selectedIcon: Icons.event_note_rounded,
    ),
    ShellTab(label: 'Profile', icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded),
  ];

  static const provider = [
    ShellTab(
      label: 'Dashboard',
      icon: Icons.space_dashboard_outlined,
      selectedIcon: Icons.space_dashboard_rounded,
    ),
    ShellTab(
      label: 'Services',
      icon: Icons.storefront_outlined,
      selectedIcon: Icons.storefront_rounded,
    ),
    ShellTab(
      label: 'Requests',
      icon: Icons.inbox_outlined,
      selectedIcon: Icons.inbox_rounded,
      badgeCount: _pendingRequests,
    ),
    ShellTab(label: 'Profile', icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded),
  ];

  static const admin = [
    ShellTab(
      label: 'Overview',
      icon: Icons.space_dashboard_outlined,
      selectedIcon: Icons.space_dashboard_rounded,
    ),
    ShellTab(
      label: 'Providers',
      icon: Icons.verified_user_outlined,
      selectedIcon: Icons.verified_user_rounded,
      badgeCount: _pendingProviders,
    ),
    ShellTab(
      label: 'Categories',
      icon: Icons.category_outlined,
      selectedIcon: Icons.category_rounded,
    ),
    ShellTab(label: 'Accounts', icon: Icons.group_outlined, selectedIcon: Icons.group_rounded),
  ];
}
