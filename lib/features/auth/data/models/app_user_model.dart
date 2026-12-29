import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/app_user.dart';

/// Firestore (de)serialisation for [AppUser].
class AppUserModel {
  AppUserModel._();

  static AppUser fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return AppUser(
      uid: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      city: data['city'] as String? ?? '',
      role: UserRole.parse(data['role'] as String?),
      isActive: data['isActive'] as bool? ?? true,
      isApproved: data['isApproved'] as bool? ?? true,
      createdAt: readDate(data['createdAt']),
    );
  }

  /// Document written when a new account is registered.
  static Map<String, dynamic> toNewDoc({
    required String name,
    required String email,
    required String phone,
    required String city,
    required UserRole role,
  }) =>
      {
        'name': name,
        'email': email,
        'phone': phone,
        'city': city,
        'role': role.name,
        'isActive': true,
        // Customers need no approval; providers wait for an admin.
        'isApproved': role != UserRole.provider,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
