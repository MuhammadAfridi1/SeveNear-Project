import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../catalog/presentation/providers/catalog_provider.dart';
import '../providers/admin_provider.dart';

/// Admin home: platform numbers, items needing attention, management links.
class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final catalog = context.watch<CatalogProvider>();
    final name = context.watch<AuthProvider>().user?.name ?? 'Admin';
    final pending = admin.pendingProviders.length;

    return AppPage(
      onRefresh: admin.refreshBookingCount,
      header: GradientHeader(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ADMIN CONSOLE',
                    style: AppText.overline.copyWith(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  const Gap(Space.xxs),
                  Text(
                    'Platform overview',
                    style: AppText.headline.copyWith(color: Colors.white),
                  ),
                  Text(
                    'Keep the marketplace safe and organised.',
                    style: AppText.body.copyWith(
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(Space.sm),
            Semantics(
              button: true,
              label: 'My account',
              child: GestureDetector(
                onTap: () => context.push(AppRoutes.account),
                child: InitialsAvatar(name, size: 46),
              ),
            ),
          ],
        ),
      ),
      children: [
        // ---- Needs attention ----
        if (pending > 0)
          AppCard(
            color: AppColors.warningSoft,
            onTap: () => context.go(AppRoutes.adminProviders),
            child: Row(
              children: [
                const IconBox(Icons.pending_actions_rounded, color: AppColors.warning),
                const Gap(Space.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${Formatters.plural(pending, 'provider')} waiting',
                        style: AppText.subtitle,
                      ),
                      Text('Review and approve new accounts', style: AppText.caption),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.warning),
              ],
            ),
          )
        else
          const InfoBanner(
            'There are no providers waiting for approval.',
            title: 'All caught up',
            icon: Icons.check_circle_outline_rounded,
            tone: Tone.success,
          ),

        // ---- Numbers ----
        const SectionHeader('At a glance'),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 560 ? 4 : 2;
            final width =
                (constraints.maxWidth - Space.sm * (columns - 1)) / columns;
            final tiles = [
              StatTile(
                icon: Icons.group_outlined,
                value: '${admin.userCount}',
                label: 'Accounts',
                onTap: () => context.go(AppRoutes.adminUsers),
              ),
              StatTile(
                icon: Icons.engineering_outlined,
                color: AppColors.success,
                value: '${admin.providers.length}',
                label: 'Providers',
                onTap: () => context.go(AppRoutes.adminProviders),
              ),
              StatTile(
                icon: Icons.category_outlined,
                color: const Color(0xFF8B5CF6),
                value: '${catalog.categories.length}',
                label: 'Categories',
                onTap: () => context.go(AppRoutes.adminCategories),
              ),
              StatTile(
                icon: Icons.event_note_outlined,
                color: AppColors.accent,
                value: '${admin.bookingCount}',
                label: 'Bookings',
              ),
            ];
            return Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final tile in tiles) SizedBox(width: width, child: tile),
              ],
            );
          },
        ),

        // ---- Management ----
        const SectionHeader('Manage'),
        MenuTile(
          icon: Icons.verified_user_outlined,
          title: 'Providers',
          subtitle: 'Approve, suspend or reactivate',
          onTap: () => context.go(AppRoutes.adminProviders),
        ),
        const Gap(Space.xs),
        MenuTile(
          icon: Icons.category_outlined,
          color: const Color(0xFF8B5CF6),
          title: 'Categories',
          subtitle: 'Organise the service catalogue',
          onTap: () => context.go(AppRoutes.adminCategories),
        ),
        const Gap(Space.xs),
        MenuTile(
          icon: Icons.group_outlined,
          color: AppColors.success,
          title: 'All accounts',
          subtitle: 'Customers, providers and admins',
          onTap: () => context.go(AppRoutes.adminUsers),
        ),
      ],
    );
  }
}
