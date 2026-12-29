import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../catalog/domain/entities/service_listing.dart';
import '../../../catalog/presentation/providers/provider_services_provider.dart';
import '../../../catalog/presentation/widgets/service_card.dart';

/// The provider's own services: add, edit and show / hide them.
class ManageServicesPage extends StatelessWidget {
  const ManageServicesPage({super.key});

  void _openForm(BuildContext context, [ServiceListing? service]) {
    final user = context.read<AuthProvider>().user;
    if (service == null && !(user?.canPublishServices ?? false)) {
      showAppSnack(
        context,
        'You can add services after an administrator approves you.',
        isError: true,
      );
      return;
    }
    context.push(AppRoutes.providerServiceForm, extra: service);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProviderServicesProvider>();
    final user = context.watch<AuthProvider>().user;
    final total = provider.services.length;

    return AppPage(
      title: 'My services',
      subtitle: total == 0
          ? 'List what you offer so customers can book you.'
          : '${provider.activeCount} live · ${Formatters.plural(total, 'service')}',
      actions: [
        CircleIconButton(
          icon: Icons.add_rounded,
          tooltip: 'Add service',
          onPressed: () => _openForm(context),
        ),
      ],
      floatingActionButton: total == 0
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New service'),
            ),
      children: [
        if (user != null && !user.isApproved) ...[
          const InfoBanner(
            'You can publish services once an administrator approves your account.',
            title: 'Awaiting approval',
            icon: Icons.hourglass_top_rounded,
            tone: Tone.warning,
          ),
          const Gap(Space.md),
        ],
        if (provider.isLoading)
          const SkeletonList(itemHeight: 150)
        else if (provider.services.isEmpty)
          EmptyState(
            icon: Icons.storefront_outlined,
            title: 'No services yet',
            message: 'Add your first service so customers can find you.',
            actionLabel: 'Add a service',
            onAction: () => _openForm(context),
          )
        else
          for (final service in provider.services)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: _ServiceItem(
                service: service,
                onEdit: () => _openForm(context, service),
                onToggle: (visible) => runWithFeedback(
                  context,
                  () => provider.setActive(service, visible),
                  successMessage: visible
                      ? 'Service is now visible to customers'
                      : 'Service hidden from customers',
                ),
              ),
            ),
      ],
    );
  }
}

class _ServiceItem extends StatelessWidget {
  const _ServiceItem({
    required this.service,
    required this.onEdit,
    required this.onToggle,
  });

  final ServiceListing service;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(service.categoryIconKey);
    return AppCard(
      onTap: onEdit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ServiceThumbnail(style: style, size: 52),
              const Gap(Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.subtitle,
                    ),
                    Text(
                      '${service.categoryName} · ${service.city}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption,
                    ),
                    const Gap(Space.xxs),
                    Text(Formatters.price(service.price), style: AppText.price),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit service',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, color: AppColors.muted),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: Space.xs),
            child: Divider(),
          ),
          Row(
            children: [
              StatusBadge(
                service.isActive ? 'Live' : 'Hidden',
                tone: service.isActive ? Tone.success : Tone.neutral,
                icon: service.isActive
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              const Gap(Space.xs),
              Expanded(
                child: Text(
                  service.isActive ? 'Customers can book it' : 'Not shown to customers',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption,
                ),
              ),
              Switch(
                value: service.isActive,
                onChanged: onToggle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
