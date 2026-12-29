import '../../../auth/domain/entities/app_user.dart';
import '../repositories/admin_repository.dart';

class WatchUsers {
  const WatchUsers(this._repository);
  final AdminRepository _repository;

  Stream<List<AppUser>> call() => _repository.watchUsers();
}

class SetUserActive {
  const SetUserActive(this._repository);
  final AdminRepository _repository;

  Future<void> call(String uid, bool isActive) =>
      _repository.setUserActive(uid, isActive);
}

class SetProviderApproved {
  const SetProviderApproved(this._repository);
  final AdminRepository _repository;

  Future<void> call(String uid, bool isApproved) =>
      _repository.setProviderApproved(uid, isApproved);
}

class CountBookings {
  const CountBookings(this._repository);
  final AdminRepository _repository;

  Future<int> call() => _repository.countBookings();
}
