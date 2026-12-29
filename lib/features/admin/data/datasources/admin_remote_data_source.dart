import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../auth/data/models/app_user_model.dart';
import '../../../auth/domain/entities/app_user.dart';

/// Firestore access used by administrators.
class AdminRemoteDataSource {
  AdminRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirestorePaths.users);

  Stream<List<AppUser>> watchUsers() {
    return _users.snapshots().map((snapshot) {
      final list = snapshot.docs.map(AppUserModel.fromDoc).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  Future<void> setUserActive(String uid, bool isActive) =>
      _users.doc(uid).update({'isActive': isActive});

  Future<void> setProviderApproved(String uid, bool isApproved) =>
      _users.doc(uid).update({'isApproved': isApproved});

  Future<int> countBookings() async {
    final result =
        await _firestore.collection(FirestorePaths.bookings).count().get();
    return result.count ?? 0;
  }
}
