import '../../domain/entities/booking.dart';

/// The filter tabs on "My bookings" (customer) and "Requests" (provider).
enum BookingFilter {
  active('Active'),
  newRequests('New'),
  upcoming('Upcoming'),
  completed('Completed'),
  closed('Closed'),
  all('All');

  const BookingFilter(this.label);

  final String label;

  /// Tabs shown to customers and providers.
  static const customerTabs = [active, completed, closed, all];
  static const providerTabs = [newRequests, upcoming, completed, closed, all];

  bool matches(Booking booking) => switch (this) {
        BookingFilter.active => booking.isOpen,
        BookingFilter.newRequests => booking.status == BookingStatus.pending,
        BookingFilter.upcoming => booking.status == BookingStatus.accepted,
        BookingFilter.completed => booking.status == BookingStatus.completed,
        BookingFilter.closed => booking.isDropped,
        BookingFilter.all => true,
      };

  List<Booking> apply(List<Booking> bookings) =>
      bookings.where(matches).toList();
}
