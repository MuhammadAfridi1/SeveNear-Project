import '../../../auth/domain/entities/app_user.dart';
import '../entities/booking.dart';

/// Contract for booking persistence.
abstract class BookingRepository {
  /// Bookings belonging to [userId] — as customer or provider depending on
  /// [role].
  Stream<List<Booking>> watchBookings(String userId, UserRole role);

  Future<void> createBooking(Booking booking);

  Future<void> updateStatus(String bookingId, BookingStatus status);
}
