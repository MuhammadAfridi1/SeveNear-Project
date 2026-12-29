import '../../../../core/errors/app_exception.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/admin_remote_data_source.dart';

/// Firestore-backed [AdminRepository].
class AdminRepositoryImpl implements AdminRepository {
  AdminRepositoryImpl(this._remote);

  final AdminRemoteDataSource _remote;

  @override
  Stream<List<AppUser>> watchUsers() => _remote.watchUsers();

  @override
  Future<void> setUserActive(String uid, bool isActive) =>
      _guard(() => _remote.setUserActive(uid, isActive));

  @override
  Future<void> setProviderApproved(String uid, bool isApproved) =>
      _guard(() => _remote.setProviderApproved(uid, isApproved));

  @override
  Future<int> countBookings() => _guard(_remote.countBookings);

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw AppException.from(error);
    }
  }
}
