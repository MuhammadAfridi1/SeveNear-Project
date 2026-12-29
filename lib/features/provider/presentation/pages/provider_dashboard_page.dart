import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../bookings/domain/entities/booking.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import '../../../catalog/presentation/providers/provider_services_provider.dart';

/// Provider home: earnings, job stats, next job and quick actions.
class ProviderDashboardPage extends StatelessWidget {
  const ProviderDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final bookings = context.watch<BookingProvider>();
    final services = context.watch<ProviderServicesProvider>();
    if (user == null) return const SizedBox.shrink();

    final pending = bookings.count(BookingStatus.pending);
    final next = bookings.nextUpcoming;

    return AppPage(
      header: _DashboardHeader(
        user: user,
        earned: bookings.completedValue,
        jobsDone: bookings.count(BookingStatus.completed),
        onProfile: () => context.go(AppRoutes.providerProfile),
      ),
      children: [
        if (!user.isApproved) ...[
          const InfoBanner(
            'Your account is being reviewed by our team. You can publish '
            'services as soon as it is approved.',
            title: 'Verification in progress',
            icon: Icons.hourglass_top_rounded,
            tone: Tone.warning,
          ),
          const Gap(Space.md),
        ],

        // ---- Stats ----
        _StatGrid(
          children: [
            StatTile(
              icon: Icons.notifications_active_outlined,
              color: AppColors.accent,
              value: '$pending',
              label: 'New requests',
              onTap: () => context.go(AppRoutes.providerRequests),
            ),
            StatTile(
              icon: Icons.event_available_rounded,
              value: '${bookings.count(BookingStatus.accepted)}',
              label: 'Upcoming jobs',
              onTap: () => context.go(AppRoutes.providerRequests),
            ),
            StatTile(
              icon: Icons.task_alt_rounded,
              color: AppColors.success,
              value: '${bookings.count(BookingStatus.completed)}',
              label: 'Completed',
            ),
            StatTile(
              icon: Icons.storefront_rounded,
              color: const Color(0xFF0B8FD6),
              value: '${services.activeCount}/${services.services.length}',
              label: 'Live services',
              onTap: () => context.go(AppRoutes.providerServices),
            ),
          ],
        ),

        // ---- Next job ----
        const SectionHeader('Next job'),
        if (next == null)
          AppCard(
            child: Row(
              children: [
                const IconBox(Icons.free_breakfast_outlined, color: AppColors.muted),
                const Gap(Space.sm),
                Expanded(
                  child: Text(
                    pending > 0
                        ? 'No confirmed jobs yet. You have $pending '
                            '${pending == 1 ? 'request' : 'requests'} waiting.'
                        : 'No upcoming jobs. New requests will appear here.',
                    style: AppText.body,
                  ),
                ),
              ],
            ),
          )
        else
          _NextJobCard(
            booking: next,
            onTap: () => context.go(AppRoutes.providerRequests),
          ),

        // ---- Quick actions ----
        const SectionHeader('Quick actions'),
        MenuTile(
          icon: Icons.add_business_outlined,
          title: 'Add a new service',
          subtitle: 'Reach more customers',
          onTap: () {
            if (user.canPublishServices) {
              context.push(AppRoutes.providerServiceForm);
            } else {
              showAppSnack(
                context,
                'You can add services after an administrator approves you.',
                isError: true,
              );
            }
          },
        ),
        const Gap(Space.xs),
        MenuTile(
          icon: Icons.inbox_outlined,
          color: AppColors.accent,
          title: 'Booking requests',
          subtitle: 'Accept, reject or complete jobs',
          trailing: pending > 0 ? _CountBadge(pending) : null,
          onTap: () => context.go(AppRoutes.providerRequests),
        ),
      ],
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.user,
    required this.earned,
    required this.jobsDone,
    required this.onProfile,
  });

  final AppUser user;
  final num earned;
  final int jobsDone;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final soft = Colors.white.withValues(alpha: 0.75);
    return GradientHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(Formatters.greeting(), style: AppText.body.copyWith(color: soft)),
                    Text(
                      Formatters.firstName(user.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.headline.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: 'Profile',
                child: GestureDetector(
                  onTap: onProfile,
                  child: InitialsAvatar(user.name, size: 46),
                ),
              ),
            ],
          ),
          const Gap(Space.lg),
          // Earnings card.
          Container(
            padding: const EdgeInsets.all(Space.md),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(Radii.lg),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Earned from completed jobs', style: AppText.caption.copyWith(color: soft)),
                      const Gap(Space.xxs),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          Formatters.price(earned),
                          style: AppText.display.copyWith(color: Colors.white, fontSize: 28),
                        ),
                      ),
                    ],
                  ),
                ),
                const Gap(Space.sm),
                StatusBadge(
                  Formatters.plural(jobsDone, 'job'),
                  tone: Tone.accent,
                  icon: Icons.task_alt_rounded,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Two columns of stat tiles (more on wide screens).
class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 4 : 2;
        final width =
            (constraints.maxWidth - Space.sm * (columns - 1)) / columns;
        return Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class _NextJobCard extends StatelessWidget {
  const _NextJobCard({required this.booking, required this.onTap});

  final Booking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(booking.categoryIconKey);
    return AppCard(
      onTap: onTap,
      raised: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBox(style.icon, color: style.color),
              const Gap(Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.serviceTitle, style: AppText.subtitle),
                    Text('for ${booking.customerName}', style: AppText.caption),
                  ],
                ),
              ),
            ],
          ),
          const Gap(Space.sm),
          Container(
            padding: const EdgeInsets.all(Space.sm),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(Radii.sm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded, size: 16, color: AppColors.primary),
                    const Gap(Space.xs),
                    Expanded(
                      child: Text(
                        Formatters.friendlyDateTime(booking.scheduledAt),
                        style: AppText.bodyStrong.copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
                const Gap(Space.xxs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.place_outlined, size: 16, color: AppColors.body),
                    const Gap(Space.xs),
                    Expanded(child: Text(booking.address, style: AppText.caption.copyWith(color: AppColors.body))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        '$count',
        style: AppText.label.copyWith(color: Colors.white, fontSize: 12),
      ),
    );
  }
}
