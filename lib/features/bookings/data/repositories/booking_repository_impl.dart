import '../../../../core/errors/app_exception.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';
import '../datasources/booking_remote_data_source.dart';

/// Firestore-backed [BookingRepository].
class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl(this._remote);

  final BookingRemoteDataSource _remote;

  @override
  Stream<List<Booking>> watchBookings(String userId, UserRole role) =>
      _remote.watchBookings(userId, role);

  @override
  Future<void> createBooking(Booking booking) =>
      _guard(() => _remote.createBooking(booking));

  @override
  Future<void> updateStatus(String bookingId, BookingStatus status) =>
      _guard(() => _remote.updateStatus(bookingId, status));

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw AppException.from(error);
    }
  }
}
