import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui.dart';
import '../../../bookings/domain/entities/booking.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import '../../../bookings/presentation/widgets/booking_card.dart';
import '../../../bookings/presentation/widgets/booking_filter.dart';

/// The customer's bookings, grouped by filter tabs, with cancel.
class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  static const _tabs = BookingFilter.customerTabs;
  BookingFilter _filter = BookingFilter.active;

  Future<void> _cancel(Booking booking) async {
    final provider = context.read<BookingProvider>();
    final confirmed = await confirmAction(
      context,
      title: 'Cancel this booking?',
      message: 'Your request for "${booking.serviceTitle}" will be cancelled.',
      confirmLabel: 'Cancel booking',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await runWithFeedback(
      context,
      () => provider.setStatus(booking, BookingStatus.cancelled),
      successMessage: 'Booking cancelled',
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final items = _filter.apply(provider.bookings);
    // Active bookings: soonest first. Others: most recent first.
    if (_filter == BookingFilter.active) {
      items.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    }

    return AppPage(
      title: 'My bookings',
      subtitle: 'Track and manage your visits.',
      children: [
        EdgeToEdge(
          builder: (context, padding) => ChoiceChipBar(
            padding: padding,
            options: [
              for (final tab in _tabs)
                ChipOption(tab.label, count: tab.apply(provider.bookings).length),
            ],
            selectedIndex: _tabs.indexOf(_filter),
            onSelected: (i) => setState(() => _filter = _tabs[i]),
          ),
        ),
        const Gap(Space.md),
        if (provider.isLoading)
          const SkeletonList(itemHeight: 220)
        else if (items.isEmpty)
          EmptyState(
            icon: Icons.event_note_outlined,
            title: _filter == BookingFilter.active
                ? 'No active bookings'
                : 'Nothing here yet',
            message: provider.error ??
                'When you book a service it will show up here.',
            actionLabel: 'Explore services',
            onAction: () => context.go(AppRoutes.explore),
          )
        else
          for (final booking in items)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: BookingCard(
                booking: booking,
                viewer: BookingViewer.customer,
                onCancel: booking.canCustomerCancel ? () => _cancel(booking) : null,
              ),
            ),
      ],
    );
  }
}
