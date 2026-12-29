import '../../../../core/utils/user_scoped_notifier.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/booking.dart';
import '../../domain/usecases/booking_usecases.dart';

/// Bookings of the signed-in customer or provider.
class BookingProvider extends UserScopedNotifier {
  BookingProvider({
    required this._watchBookings,
    required this._createBooking,
    required UpdateBookingStatus updateBookingStatus,
  }) : _updateStatus = updateBookingStatus;

  final WatchBookings _watchBookings;
  final CreateBooking _createBooking;
  final UpdateBookingStatus _updateStatus;

  List<Booking> _bookings = const [];
  bool _loaded = false;
  String? _error;

  List<Booking> get bookings => _bookings;
  bool get isLoading => !_loaded;
  String? get error => _error;

  /// `null` means "All".
  List<Booking> withStatus(BookingStatus? status) => status == null
      ? _bookings
      : _bookings.where((b) => b.status == status).toList();

  int count(BookingStatus status) =>
      _bookings.where((b) => b.status == status).length;

  /// Total value of completed jobs (a provider's earnings).
  num get completedValue => _bookings
      .where((b) => b.status == BookingStatus.completed)
      .fold<num>(0, (sum, b) => sum + b.price);

  /// The next confirmed visit that is still in the future, if any.
  Booking? get nextUpcoming {
    final now = DateTime.now();
    final upcoming = _bookings
        .where((b) =>
            b.status == BookingStatus.accepted && b.scheduledAt.isAfter(now))
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  @override
  void onBind(AppUser user) {
    // Admins do not own bookings, so there is nothing to subscribe to.
    if (user.isAdmin) return;
    track(_watchBookings(user.uid, user.role).listen((data) {
      _bookings = data;
      _loaded = true;
      notifyListeners();
    }, onError: (_) {
      _error = 'Could not load bookings.';
      _loaded = true;
      notifyListeners();
    }));
  }

  @override
  void onReset() {
    _bookings = const [];
    _loaded = false;
    _error = null;
  }

  Future<String?> create(Booking booking) => guard(() async {
        await _createBooking(booking);
      });

  Future<String?> setStatus(Booking booking, BookingStatus status) =>
      guard(() => _updateStatus(booking.id, status));
}
