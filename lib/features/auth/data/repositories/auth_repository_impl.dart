import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

/// Firebase-backed [AuthRepository]. Converts any low-level failure into an
/// [AppException] with a user-friendly message.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Stream<AppUser?> watchSession() => _remote.watchSession();

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(() => _remote.signIn(email, password));

  @override
  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String city,
    required UserRole role,
  }) =>
      _guard(() => _remote.register(
            name: name,
            email: email,
            phone: phone,
            password: password,
            city: city,
            role: role,
          ));

  @override
  Future<void> signOut() => _guard(_remote.signOut);

  @override
  Future<void> updateProfile({
    required String uid,
    required String name,
    required String phone,
    required String city,
  }) =>
      _guard(() => _remote.updateProfile(
            uid: uid,
            name: name,
            phone: phone,
            city: city,
          ));

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw AppException.from(error);
    }
  }
}
