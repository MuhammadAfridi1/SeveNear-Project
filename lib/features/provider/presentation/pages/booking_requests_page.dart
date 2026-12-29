import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui.dart';
import '../../../bookings/domain/entities/booking.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import '../../../bookings/presentation/widgets/booking_card.dart';
import '../../../bookings/presentation/widgets/booking_filter.dart';

/// The provider's jobs: accept or reject new requests, complete or cancel
/// accepted ones.
class BookingRequestsPage extends StatefulWidget {
  const BookingRequestsPage({super.key});

  @override
  State<BookingRequestsPage> createState() => _BookingRequestsPageState();
}

class _BookingRequestsPageState extends State<BookingRequestsPage> {
  static const _tabs = BookingFilter.providerTabs;
  BookingFilter _filter = BookingFilter.newRequests;

  /// Changes the status, asking for confirmation first when [confirmTitle]
  /// is given (used for the destructive actions).
  Future<void> _update(
    Booking booking,
    BookingStatus status,
    String successMessage, {
    String? confirmTitle,
  }) async {
    final provider = context.read<BookingProvider>();
    if (confirmTitle != null) {
      final confirmed = await confirmAction(
        context,
        title: confirmTitle,
        message: '${booking.serviceTitle} for ${booking.customerName}',
        confirmLabel: 'Yes, continue',
        destructive: true,
      );
      if (!confirmed || !mounted) return;
    }
    await runWithFeedback(
      context,
      () => provider.setStatus(booking, status),
      successMessage: successMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final items = _filter.apply(provider.bookings);
    // Open work: soonest first.
    if (_filter == BookingFilter.newRequests || _filter == BookingFilter.upcoming) {
      items.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    }

    return AppPage(
      title: 'Requests',
      subtitle: 'Respond quickly to win more jobs.',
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
          const SkeletonList(itemHeight: 240)
        else if (items.isEmpty)
          EmptyState(
            icon: Icons.inbox_outlined,
            title: _filter == BookingFilter.newRequests
                ? 'No new requests'
                : 'Nothing here',
            message: provider.error ??
                'New customer requests will appear here.',
          )
        else
          for (final booking in items)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: _card(booking),
            ),
      ],
    );
  }

  Widget _card(Booking booking) {
    return BookingCard(
      booking: booking,
      viewer: BookingViewer.provider,
      onAccept: booking.canProviderRespond
          ? () => _update(booking, BookingStatus.accepted, 'Booking accepted')
          : null,
      onReject: booking.canProviderRespond
          ? () => _update(
                booking,
                BookingStatus.rejected,
                'Request rejected',
                confirmTitle: 'Reject this request?',
              )
          : null,
      onComplete: booking.canProviderFinish
          ? () => _update(booking, BookingStatus.completed, 'Job marked as completed')
          : null,
      onCancel: booking.canProviderFinish
          ? () => _update(
                booking,
                BookingStatus.cancelled,
                'Booking cancelled',
                confirmTitle: 'Cancel this booking?',
              )
          : null,
    );
  }
}
