/// Lifecycle of a booking.
///
/// pending → accepted | rejected (provider) | cancelled (customer)
/// accepted → completed | cancelled (provider)
/// rejected, completed and cancelled are final.
enum BookingStatus {
  pending,
  accepted,
  completed,
  rejected,
  cancelled;

  String get label => switch (this) {
        BookingStatus.pending => 'Pending',
        BookingStatus.accepted => 'Accepted',
        BookingStatus.completed => 'Completed',
        BookingStatus.rejected => 'Rejected',
        BookingStatus.cancelled => 'Cancelled',
      };

  static BookingStatus parse(String? value) => BookingStatus.values.firstWhere(
        (status) => status.name == value,
        orElse: () => BookingStatus.pending,
      );
}

/// A customer's request for a service on a given date.
class Booking {
  const Booking({
    required this.id,
    required this.serviceId,
    required this.serviceTitle,
    required this.categoryIconKey,
    required this.customerId,
    required this.customerName,
    required this.providerId,
    required this.providerName,
    required this.scheduledAt,
    required this.address,
    required this.notes,
    required this.price,
    this.status = BookingStatus.pending,
    this.createdAt,
  });

  final String id;
  final String serviceId;
  final String serviceTitle;
  final String categoryIconKey;
  final String customerId;
  final String customerName;
  final String providerId;
  final String providerName;
  final DateTime scheduledAt;
  final String address;
  final String notes;
  final num price;
  final BookingStatus status;
  final DateTime? createdAt;

  /// Short reference shown in the UI, e.g. `#SN-1A2B`.
  String get code => id.length >= 4
      ? '#SN-${id.substring(0, 4).toUpperCase()}'
      : '#SN-NEW';

  /// Customers may cancel only while the request is still pending.
  bool get canCustomerCancel => status == BookingStatus.pending;

  bool get canProviderRespond => status == BookingStatus.pending;

  bool get canProviderFinish => status == BookingStatus.accepted;

  /// Still in progress: waiting for the provider, or confirmed.
  bool get isOpen =>
      status == BookingStatus.pending || status == BookingStatus.accepted;

  /// Ended without the job being done (rejected or cancelled).
  bool get isDropped =>
      status == BookingStatus.rejected || status == BookingStatus.cancelled;
}
