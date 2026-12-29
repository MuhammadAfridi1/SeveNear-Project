import '../entities/app_user.dart';

/// Contract for everything related to authentication and the user profile.
///
/// The domain layer depends only on this abstraction; the Firebase
/// implementation lives in the data layer.
abstract class AuthRepository {
  /// Emits the signed-in user (with profile data) or `null` when signed out.
  Stream<AppUser?> watchSession();

  Future<void> signIn({required String email, required String password});

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String city,
    required UserRole role,
  });

  Future<void> signOut();

  Future<void> updateProfile({
    required String uid,
    required String name,
    required String phone,
    required String city,
  });
}
