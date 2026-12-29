import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/booking.dart';
import '../models/booking_model.dart';

/// Firestore access for the `bookings` collection.
class BookingRemoteDataSource {
  BookingRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection(FirestorePaths.bookings);

  Stream<List<Booking>> watchBookings(String userId, UserRole role) {
    final field = role == UserRole.provider ? 'providerId' : 'customerId';
    return _bookings.where(field, isEqualTo: userId).snapshots().map(
      (snapshot) {
        final list = snapshot.docs.map(BookingModel.fromDoc).toList();
        // Latest visit first.
        list.sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
        return list;
      },
    );
  }

  Future<void> createBooking(Booking booking) =>
      _bookings.add(BookingModel.toNewDoc(booking));

  Future<void> updateStatus(String id, BookingStatus status) =>
      _bookings.doc(id).update({'status': status.name});
}
