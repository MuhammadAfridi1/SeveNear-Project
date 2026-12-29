import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/service_category.dart';
import '../../domain/entities/service_listing.dart';

/// Firestore (de)serialisation for [ServiceCategory].
class ServiceCategoryModel {
  ServiceCategoryModel._();

  static ServiceCategory fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return ServiceCategory(
      id: doc.id,
      name: data['name'] as String? ?? '',
      iconKey: data['iconKey'] as String? ?? 'general',
    );
  }

  static Map<String, dynamic> toMap(ServiceCategory category) => {
        'name': category.name,
        'iconKey': category.iconKey,
      };
}

/// Firestore (de)serialisation for [ServiceListing].
class ServiceListingModel {
  ServiceListingModel._();

  static ServiceListing fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return ServiceListing(
      id: doc.id,
      providerId: data['providerId'] as String? ?? '',
      providerName: data['providerName'] as String? ?? '',
      categoryId: data['categoryId'] as String? ?? '',
      categoryName: data['categoryName'] as String? ?? '',
      categoryIconKey: data['categoryIconKey'] as String? ?? 'general',
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      price: data['price'] as num? ?? 0,
      city: data['city'] as String? ?? '',
      isActive: data['isActive'] as bool? ?? true,
      createdAt: readDate(data['createdAt']),
    );
  }

  static Map<String, dynamic> toMap(ServiceListing service) => {
        'providerId': service.providerId,
        'providerName': service.providerName,
        'categoryId': service.categoryId,
        'categoryName': service.categoryName,
        'categoryIconKey': service.categoryIconKey,
        'title': service.title,
        'description': service.description,
        'price': service.price,
        'city': service.city,
        'isActive': service.isActive,
      };
}
