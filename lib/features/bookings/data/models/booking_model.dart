import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/booking.dart';

/// Firestore (de)serialisation for [Booking].
class BookingModel {
  BookingModel._();

  static Booking fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Booking(
      id: doc.id,
      serviceId: data['serviceId'] as String? ?? '',
      serviceTitle: data['serviceTitle'] as String? ?? '',
      categoryIconKey: data['categoryIconKey'] as String? ?? 'general',
      customerId: data['customerId'] as String? ?? '',
      customerName: data['customerName'] as String? ?? '',
      providerId: data['providerId'] as String? ?? '',
      providerName: data['providerName'] as String? ?? '',
      scheduledAt: readDate(data['scheduledAt']) ?? DateTime.now(),
      address: data['address'] as String? ?? '',
      notes: data['notes'] as String? ?? '',
      price: data['price'] as num? ?? 0,
      status: BookingStatus.parse(data['status'] as String?),
      createdAt: readDate(data['createdAt']),
    );
  }

  static Map<String, dynamic> toNewDoc(Booking booking) => {
        'serviceId': booking.serviceId,
        'serviceTitle': booking.serviceTitle,
        'categoryIconKey': booking.categoryIconKey,
        'customerId': booking.customerId,
        'customerName': booking.customerName,
        'providerId': booking.providerId,
        'providerName': booking.providerName,
        'scheduledAt': Timestamp.fromDate(booking.scheduledAt),
        'address': booking.address,
        'notes': booking.notes,
        'price': booking.price,
        'status': BookingStatus.pending.name,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
