import 'package:flutter/material.dart';

import '../../../../core/ui.dart';
import '../../domain/entities/service_listing.dart';

/// Full-width service card for lists (Home, Explore).
class ServiceCard extends StatelessWidget {
  const ServiceCard({super.key, required this.service, required this.onTap});

  final ServiceListing service;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(service.categoryIconKey);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ServiceThumbnail(style: style, size: context.isSmallPhone ? 56 : 68),
            const Gap(Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.categoryName.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.overline.copyWith(color: style.color),
                  ),
                  const Gap(2),
                  Text(
                    service.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.subtitle,
                  ),
                  const Gap(Space.xxs),
                  _MetaLine(
                    icon: Icons.person_outline_rounded,
                    text: '${service.providerName} · ${service.city}',
                  ),
                  const Gap(Space.xs),
                  Row(
                    children: [
                      Text('From ', style: AppText.caption),
                      Flexible(
                        child: Text(
                          Formatters.price(service.price),
                          style: AppText.price,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

/// Narrow card for horizontal carousels ("Near you").
class ServiceCardCompact extends StatelessWidget {
  const ServiceCardCompact({
    super.key,
    required this.service,
    required this.onTap,
    this.width = 220,
  });

  final ServiceListing service;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(service.categoryIconKey);
    return SizedBox(
      width: width,
      child: AppCard(
        onTap: onTap,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Coloured banner with the category icon.
            Container(
              height: 92,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(style.color, Colors.white, 0.80)!,
                    Color.lerp(style.color, Colors.white, 0.60)!,
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -8,
                    bottom: -14,
                    child: Icon(
                      style.icon,
                      size: 92,
                      color: style.color.withValues(alpha: 0.22),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: StatusBadge(
                      service.categoryName,
                      tone: Tone.neutral,
                      icon: style.icon,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.subtitle,
                  ),
                  const Gap(2),
                  _MetaLine(
                    icon: Icons.person_outline_rounded,
                    text: service.providerName,
                  ),
                  const Gap(Space.xs),
                  Text(Formatters.price(service.price), style: AppText.price),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rounded square with the category's colour and icon.
class ServiceThumbnail extends StatelessWidget {
  const ServiceThumbnail({super.key, required this.style, this.size = 68});

  final CategoryStyle style;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.md),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(style.color, Colors.white, 0.82)!,
            Color.lerp(style.color, Colors.white, 0.66)!,
          ],
        ),
      ),
      child: Icon(style.icon, color: style.color, size: size * 0.46),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.muted),
        const Gap(Space.xxs),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption,
          ),
        ),
      ],
    );
  }
}
