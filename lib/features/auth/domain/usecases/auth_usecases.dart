import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Streams the current session (user + profile).
class WatchSession {
  const WatchSession(this._repository);
  final AuthRepository _repository;

  Stream<AppUser?> call() => _repository.watchSession();
}

/// Signs a user in with email and password.
class SignIn {
  const SignIn(this._repository);
  final AuthRepository _repository;

  Future<void> call({required String email, required String password}) =>
      _repository.signIn(email: email.trim(), password: password);
}

/// Creates a new account (customer or provider only).
class RegisterUser {
  const RegisterUser(this._repository);
  final AuthRepository _repository;

  Future<void> call({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String city,
    required UserRole role,
  }) {
    // Business rule: admins can never be created through registration.
    if (role == UserRole.admin) {
      throw ArgumentError('Admin accounts cannot be self-registered.');
    }
    return _repository.register(
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      password: password,
      city: city,
      role: role,
    );
  }
}

/// Signs the current user out.
class SignOut {
  const SignOut(this._repository);
  final AuthRepository _repository;

  Future<void> call() => _repository.signOut();
}

/// Updates the editable profile fields.
class UpdateProfile {
  const UpdateProfile(this._repository);
  final AuthRepository _repository;

  Future<void> call({
    required String uid,
    required String name,
    required String phone,
    required String city,
  }) =>
      _repository.updateProfile(
        uid: uid,
        name: name.trim(),
        phone: phone.trim(),
        city: city,
      );
}
