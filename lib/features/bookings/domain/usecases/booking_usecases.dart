import '../../../auth/domain/entities/app_user.dart';
import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

class WatchBookings {
  const WatchBookings(this._repository);
  final BookingRepository _repository;

  Stream<List<Booking>> call(String userId, UserRole role) =>
      _repository.watchBookings(userId, role);
}

/// Creates a booking after validating the requested date.
class CreateBooking {
  const CreateBooking(this._repository);
  final BookingRepository _repository;

  Future<void> call(Booking booking) {
    if (booking.scheduledAt.isBefore(DateTime.now())) {
      throw ArgumentError('Please choose a date and time in the future.');
    }
    return _repository.createBooking(booking);
  }
}

class UpdateBookingStatus {
  const UpdateBookingStatus(this._repository);
  final BookingRepository _repository;

  Future<void> call(String bookingId, BookingStatus status) =>
      _repository.updateStatus(bookingId, status);
}
