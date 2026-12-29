import 'package:flutter/material.dart';

import '../../../../core/ui.dart';
import '../../domain/entities/booking.dart';

/// Which side of the booking is looking at the card.
enum BookingViewer { customer, provider }

/// Booking summary used by "My bookings" and "Requests".
///
/// Action buttons appear only when their callback is given, so each screen
/// decides what the user may do.
class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.booking,
    required this.viewer,
    this.onCancel,
    this.onAccept,
    this.onReject,
    this.onComplete,
  });

  final Booking booking;
  final BookingViewer viewer;
  final VoidCallback? onCancel;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(booking.categoryIconKey);
    final counterpart = viewer == BookingViewer.customer
        ? 'with ${booking.providerName}'
        : 'for ${booking.customerName}';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---- Title row ----
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBox(style.icon, color: style.color),
              const Gap(Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.serviceTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.subtitle,
                    ),
                    Text(counterpart, style: AppText.caption),
                  ],
                ),
              ),
              const Gap(Space.xs),
              BookingStatusBadge(booking.status),
            ],
          ),
          const Gap(Space.md),

          // ---- Progress ----
          if (booking.isDropped)
            _DroppedNote(booking.status)
          else
            BookingProgress(booking.status),
          const Gap(Space.md),

          // ---- Details ----
          _Detail(
            icon: Icons.event_rounded,
            text: Formatters.friendlyDateTime(booking.scheduledAt),
          ),
          _Detail(icon: Icons.place_outlined, text: booking.address),
          if (booking.notes.isNotEmpty)
            _Detail(icon: Icons.notes_rounded, text: booking.notes),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: Space.sm),
            child: Divider(),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.code,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption,
                ),
              ),
              Text(Formatters.price(booking.price), style: AppText.price),
            ],
          ),
          ..._actions(),
        ],
      ),
    );
  }

  List<Widget> _actions() {
    final buttons = <Widget>[
      if (onReject != null)
        AppButton.danger(label: 'Reject', onPressed: onReject, compact: true),
      if (onCancel != null)
        onComplete != null
            ? AppButton.outline(label: 'Cancel', onPressed: onCancel, compact: true)
            : AppButton.danger(
                label: 'Cancel booking',
                onPressed: onCancel,
                compact: true,
              ),
      if (onAccept != null)
        AppButton.primary(label: 'Accept', onPressed: onAccept, compact: true),
      if (onComplete != null)
        AppButton.primary(
          label: 'Mark completed',
          onPressed: onComplete,
          compact: true,
        ),
    ];
    if (buttons.isEmpty) return const [];

    // The main (last) button gets more room than the secondary one.
    return [
      const Gap(Space.md),
      Row(
        children: [
          for (var i = 0; i < buttons.length; i++) ...[
            if (i > 0) const Gap(Space.xs),
            Expanded(
              flex: i == buttons.length - 1 && buttons.length > 1 ? 3 : 2,
              child: buttons[i],
            ),
          ],
        ],
      ),
    ];
  }
}

/// Coloured pill for a [BookingStatus].
class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge(this.status, {super.key});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = switch (status) {
      BookingStatus.pending => (Tone.warning, Icons.schedule_rounded),
      BookingStatus.accepted => (Tone.brand, Icons.event_available_rounded),
      BookingStatus.completed => (Tone.success, Icons.check_circle_rounded),
      BookingStatus.rejected => (Tone.danger, Icons.block_rounded),
      BookingStatus.cancelled => (Tone.neutral, Icons.close_rounded),
    };
    return StatusBadge(status.label, tone: tone, icon: icon);
  }
}

/// Three-step tracker: Requested → Accepted → Completed.
class BookingProgress extends StatelessWidget {
  const BookingProgress(this.status, {super.key});

  final BookingStatus status;

  static const _steps = ['Requested', 'Accepted', 'Completed'];

  @override
  Widget build(BuildContext context) {
    // Index of the last step that has been reached.
    final reached = switch (status) {
      BookingStatus.pending => 0,
      BookingStatus.accepted => 1,
      BookingStatus.completed => 2,
      _ => -1,
    };

    Color lineColor(bool done) =>
        done ? AppColors.primary : AppColors.border;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _steps.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i == 0 ? Colors.transparent : lineColor(reached >= i),
                      ),
                    ),
                    _StepDot(done: reached >= i),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i == _steps.length - 1
                            ? Colors.transparent
                            : lineColor(reached > i),
                      ),
                    ),
                  ],
                ),
                const Gap(6),
                Text(
                  _steps[i],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(
                    fontSize: 11,
                    fontWeight: reached >= i ? FontWeight.w700 : FontWeight.w500,
                    color: reached >= i ? AppColors.ink : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? AppColors.primary : AppColors.surface,
        border: Border.all(
          color: done ? AppColors.primary : AppColors.border,
          width: 2,
        ),
      ),
      child: done
          ? const Icon(Icons.check_rounded, size: 12, color: Colors.white)
          : null,
    );
  }
}

class _DroppedNote extends StatelessWidget {
  const _DroppedNote(this.status);

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final text = status == BookingStatus.rejected
        ? 'The provider could not take this job.'
        : 'This booking was cancelled.';
    return InfoBanner(text, icon: Icons.info_outline_rounded, tone: Tone.neutral);
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.muted),
          const Gap(Space.xs),
          Expanded(
            child: Text(text, style: AppText.caption.copyWith(color: AppColors.body)),
          ),
        ],
      ),
    );
  }
}
