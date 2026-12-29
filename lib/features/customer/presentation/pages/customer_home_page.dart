import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../catalog/domain/entities/service_listing.dart';
import '../../../catalog/presentation/providers/catalog_provider.dart';
import '../../../catalog/presentation/widgets/category_grid.dart';
import '../../../catalog/presentation/widgets/service_card.dart';

/// Customer home: greeting + search, categories, services near you,
/// recently added services and "how it works".
class CustomerHomePage extends StatelessWidget {
  const CustomerHomePage({super.key});

  void _openService(BuildContext context, ServiceListing service) =>
      context.push(AppRoutes.serviceDetails(service.id));

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final catalog = context.watch<CatalogProvider>();
    if (user == null) return const SizedBox.shrink();

    final nearYou = catalog.servicesInCity(user.city);
    final recent = catalog.services.take(5).toList();

    return AppPage(
      header: _HomeHeader(
        name: user.name,
        city: user.city,
        onSearch: () => context.go(AppRoutes.explore),
        onProfile: () => context.go(AppRoutes.profile),
      ),
      children: [
        // ---- Categories ----
        SectionHeader(
          'What do you need?',
          topPadding: 0,
          actionLabel: 'See all',
          onAction: () {
            catalog.clearFilters();
            context.go(AppRoutes.explore);
          },
        ),
        if (catalog.isLoading)
          const SkeletonList(count: 1, itemHeight: 90)
        else if (catalog.categories.isEmpty)
          Text(
            'No categories yet. An administrator can add them.',
            style: AppText.body.copyWith(color: AppColors.muted),
          )
        else
          CategoryGrid(
            categories: catalog.categories,
            onSelected: (category) {
              catalog.clearFilters();
              catalog.selectCategory(category.id);
              context.go(AppRoutes.explore);
            },
          ),

        // ---- Promise banner ----
        const Gap(Space.lg),
        const _TrustBanner(),

        // ---- Near you (horizontal carousel) ----
        if (nearYou.isNotEmpty) ...[
          SectionHeader('Near you in ${user.city}'),
          SizedBox(
            // Grows with the user's font size setting.
            height: MediaQuery.textScalerOf(context).scale(196),
            child: EdgeToEdge(
              builder: (context, padding) => ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: padding,
                itemCount: nearYou.length,
                separatorBuilder: (_, _) => const Gap(Space.sm),
                itemBuilder: (context, i) => ServiceCardCompact(
                  service: nearYou[i],
                  onTap: () => _openService(context, nearYou[i]),
                ),
              ),
            ),
          ),
        ],

        // ---- Recently added ----
        const SectionHeader('Recently added'),
        if (catalog.isLoading)
          const SkeletonList()
        else if (recent.isEmpty)
          const EmptyState(
            icon: Icons.handyman_outlined,
            title: 'No services yet',
            message: 'Providers have not published any services yet.',
          )
        else ...[
          for (final service in recent)
            ServiceCard(
              service: service,
              onTap: () => _openService(context, service),
            ),
          const Gap(Space.xs),
          AppButton.secondary(
            label: 'Browse all services',
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              catalog.clearFilters();
              context.go(AppRoutes.explore);
            },
          ),
        ],

        // ---- How it works ----
        const SectionHeader('How ServeNear works'),
        const _HowItWorks(),
      ],
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.name,
    required this.city,
    required this.onSearch,
    required this.onProfile,
  });

  final String name;
  final String city;
  final VoidCallback onSearch;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final white70 = Colors.white.withValues(alpha: 0.78);
    return GradientHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Location pill.
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.place_rounded, size: 16, color: Colors.white),
                        const Gap(6),
                        Flexible(
                          child: Text(
                            city.isEmpty ? 'Pakistan' : city,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.label.copyWith(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Gap(Space.sm),
              Semantics(
                button: true,
                label: 'Profile',
                child: GestureDetector(
                  onTap: onProfile,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
                    ),
                    child: InitialsAvatar(name, size: 40),
                  ),
                ),
              ),
            ],
          ),
          const Gap(Space.lg),
          Text(
            '${Formatters.greeting()}, ${Formatters.firstName(name)}',
            style: AppText.body.copyWith(color: white70),
          ),
          const Gap(Space.xxs),
          Text(
            'What can we help\nyou with today?',
            style: AppText.headline.copyWith(
              color: Colors.white,
              fontSize: context.isSmallPhone ? 24 : 28,
            ),
          ),
          const Gap(Space.lg),
          SearchField(onTap: onSearch),
        ],
      ),
    );
  }
}

class _TrustBanner extends StatelessWidget {
  const _TrustBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StatusBadge('ServeNear promise', tone: Tone.accent),
                const Gap(Space.sm),
                Text(
                  'Only verified professionals',
                  style: AppText.title.copyWith(color: Colors.white),
                ),
                const Gap(Space.xxs),
                Text(
                  'Every provider is reviewed by our team before they can '
                  'offer a service.',
                  style: AppText.caption.copyWith(
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
          const Gap(Space.sm),
          const Icon(Icons.verified_user_rounded, size: 56, color: Color(0xFFFFB59C)),
        ],
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    const steps = [
      (Icons.search_rounded, 'Choose a service', 'Browse by category or search.'),
      (Icons.event_rounded, 'Pick a time', 'Choose a day and time that suits you.'),
      (Icons.handshake_outlined, 'Get it done', 'The pro confirms and visits you.'),
    ];
    return AppCard(
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const Gap(Space.md),
            Row(
              children: [
                IconBox(steps[i].$1, size: 42),
                const Gap(Space.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${i + 1}. ${steps[i].$2}', style: AppText.subtitle),
                      Text(steps[i].$3, style: AppText.caption),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
