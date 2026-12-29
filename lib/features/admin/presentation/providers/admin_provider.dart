import '../../../../core/utils/user_scoped_notifier.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/usecases/admin_usecases.dart';

/// Data for the admin console: users, providers and platform stats.
class AdminProvider extends UserScopedNotifier {
  AdminProvider({
    required this._watchUsers,
    required this._setUserActive,
    required this._setProviderApproved,
    required this._countBookings,
  });

  final WatchUsers _watchUsers;
  final SetUserActive _setUserActive;
  final SetProviderApproved _setProviderApproved;
  final CountBookings _countBookings;

  List<AppUser> _users = const [];
  bool _loaded = false;
  int _bookingCount = 0;

  List<AppUser> get users => _users;
  bool get isLoading => !_loaded;
  int get bookingCount => _bookingCount;
  int get userCount => _users.length;
  List<AppUser> get providers => _users.where((u) => u.isProvider).toList();

  /// Providers waiting for an administrator to approve them.
  List<AppUser> get pendingProviders =>
      _users.where((u) => u.status == AccountStatus.pending).toList();

  /// Case-insensitive search over name, email, city and role.
  static List<AppUser> search(List<AppUser> source, String query) {
    final text = query.trim().toLowerCase();
    if (text.isEmpty) return source;
    return source
        .where((u) =>
            u.name.toLowerCase().contains(text) ||
            u.email.toLowerCase().contains(text) ||
            u.city.toLowerCase().contains(text) ||
            u.role.label.toLowerCase().contains(text))
        .toList();
  }

  @override
  void onBind(AppUser user) {
    if (!user.isAdmin) return;
    track(_watchUsers().listen((data) {
      _users = data;
      _loaded = true;
      notifyListeners();
      refreshBookingCount();
    }, onError: (_) {
      _loaded = true;
      notifyListeners();
    }));
  }

  @override
  void onReset() {
    _users = const [];
    _loaded = false;
    _bookingCount = 0;
  }

  Future<void> refreshBookingCount() async {
    try {
      _bookingCount = await _countBookings();
      notifyListeners();
    } catch (_) {
      // The count is cosmetic; keep the previous value on failure.
    }
  }

  Future<String?> setActive(AppUser user, bool isActive) =>
      guard(() => _setUserActive(user.uid, isActive));

  Future<String?> setApproved(AppUser user, bool isApproved) =>
      guard(() => _setProviderApproved(user.uid, isApproved));
}
