import '../../../auth/domain/entities/app_user.dart';

/// Contract for administrator-only operations.
abstract class AdminRepository {
  Stream<List<AppUser>> watchUsers();

  /// Suspends (`false`) or re-activates (`true`) an account.
  Future<void> setUserActive(String uid, bool isActive);

  /// Approves (`true`) or revokes (`false`) a provider's verification.
  Future<void> setProviderApproved(String uid, bool isApproved);

  Future<int> countBookings();
}
