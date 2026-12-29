import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui.dart';
import '../../../catalog/domain/entities/service_listing.dart';
import '../../../catalog/presentation/providers/catalog_provider.dart';
import '../../../catalog/presentation/widgets/service_card.dart';

/// Service details: colourful header, provider, description and a sticky
/// "Book now" bar.
class ServiceDetailsPage extends StatelessWidget {
  const ServiceDetailsPage({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final service = catalog.serviceById(serviceId);
    void back() => context.popOrGo(AppRoutes.explore);

    if (service == null) {
      return AppPage(
        onBack: back,
        children: [
          if (catalog.isLoading)
            const SkeletonList(count: 3, itemHeight: 140)
          else
            const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Service unavailable',
              message: 'This service was removed or is no longer active.',
            ),
        ],
      );
    }

    final style = CategoryStyle.of(service.categoryIconKey);
    final moreFromProvider = catalog.moreFromProvider(service);

    return AnnotatedRegion(
      value: StatusBarStyle.lightIcons,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: BottomActionBar(
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(Formatters.price(service.price), style: AppText.title),
                    ),
                    Text(
                      'Starting price',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption,
                    ),
                  ],
                ),
              ),
              const Gap(Space.md),
              Expanded(
                flex: 3,
                child: AppButton.primary(
                  label: 'Book now',
                  icon: Icons.event_available_rounded,
                  onPressed: () => context.push(AppRoutes.book(service.id)),
                ),
              ),
            ],
          ),
        ),
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              stretch: true,
              expandedHeight: math.min(260, context.screenHeight * 0.34),
              backgroundColor: style.color,
              foregroundColor: Colors.white,
              systemOverlayStyle: StatusBarStyle.lightIcons,
              automaticallyImplyLeading: false,
              leading: Padding(
                padding: const EdgeInsets.all(4),
                child: CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Back',
                  onDark: true,
                  onPressed: back,
                ),
              ),
              leadingWidth: 60,
              flexibleSpace: FlexibleSpaceBar(
                background: _HeroArt(style: style),
              ),
            ),
            SliverPadding(
              padding: context.pageInsets.copyWith(top: Space.lg, bottom: Space.xxl),
              sliver: SliverList.list(
                children: _content(context, service, style, moreFromProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    ServiceListing service,
    CategoryStyle style,
    List<ServiceListing> moreFromProvider,
  ) {
    return [
      Wrap(
        spacing: Space.xs,
        runSpacing: Space.xs,
        children: [
          StatusBadge(service.categoryName, tone: Tone.brand, icon: style.icon),
          StatusBadge(service.city, tone: Tone.neutral, icon: Icons.place_outlined),
        ],
      ),
      const Gap(Space.sm),
      Text(service.title, style: AppText.headline),
      const Gap(Space.lg),

      // ---- Provider ----
      AppCard(
        child: Row(
          children: [
            InitialsAvatar(service.providerName, size: 48),
            const Gap(Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(service.providerName, style: AppText.subtitle),
                  const Gap(2),
                  Row(
                    children: [
                      const Icon(Icons.verified_rounded, size: 16, color: AppColors.success),
                      const Gap(Space.xxs),
                      Expanded(
                        child: Text(
                          'Verified provider · ${service.city}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // ---- About ----
      const SectionHeader('About this service'),
      Text(
        service.description.isEmpty
            ? 'The provider has not added a description yet.'
            : service.description,
        style: AppText.body.copyWith(fontSize: 15),
      ),

      // ---- Good to know ----
      const SectionHeader('Good to know'),
      const AppCard(
        child: Column(
          children: [
            _CheckRow(
              icon: Icons.event_rounded,
              text: 'Choose a day and time that suits you.',
            ),
            Gap(Space.sm),
            _CheckRow(
              icon: Icons.mark_email_read_outlined,
              text: 'The provider confirms your request before the visit.',
            ),
            Gap(Space.sm),
            _CheckRow(
              icon: Icons.receipt_long_outlined,
              text: 'The final cost depends on the work and materials needed.',
            ),
          ],
        ),
      ),

      // ---- More from this provider ----
      if (moreFromProvider.isNotEmpty) ...[
        SectionHeader('More from ${Formatters.firstName(service.providerName)}'),
        for (final other in moreFromProvider)
          ServiceCard(
            service: other,
            onTap: () => context.push(AppRoutes.serviceDetails(other.id)),
          ),
      ],
    ];
  }
}

/// Category-coloured header with a big glassy icon.
class _HeroArt extends StatelessWidget {
  const _HeroArt({required this.style});

  final CategoryStyle style;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(style.color, Colors.white, 0.15)!,
            Color.lerp(style.color, Colors.black, 0.25)!,
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: -40,
            top: -30,
            child: Icon(style.icon, size: 220, color: Colors.white.withValues(alpha: 0.08)),
          ),
          Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 2),
            ),
            child: Icon(style.icon, size: 56, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconBox(icon, color: AppColors.success, size: 36),
        const Gap(Space.sm),
        Expanded(child: Text(text, style: AppText.bodyStrong)),
      ],
    );
  }
}
