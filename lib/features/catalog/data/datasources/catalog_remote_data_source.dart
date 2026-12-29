import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/service_category.dart';
import '../../domain/entities/service_listing.dart';
import '../models/catalog_models.dart';

/// Firestore access for the `categories` and `services` collections.
///
/// Queries only use a single `where` clause so no composite indexes are
/// required; ordering is done on the client.
class CatalogRemoteDataSource {
  CatalogRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _categories =>
      _firestore.collection(FirestorePaths.categories);
  CollectionReference<Map<String, dynamic>> get _services =>
      _firestore.collection(FirestorePaths.services);

  static const _defaultCategories = [
    ServiceCategory(id: '', name: 'Electrical', iconKey: 'electrical'),
    ServiceCategory(id: '', name: 'Plumbing', iconKey: 'plumbing'),
    ServiceCategory(id: '', name: 'AC service', iconKey: 'ac'),
  ];

  Stream<List<ServiceCategory>> watchCategories() {
    return _categories.snapshots().map((snapshot) {
      final list = snapshot.docs.map(ServiceCategoryModel.fromDoc).toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  Stream<List<ServiceListing>> watchActiveServices() {
    return _services.where('isActive', isEqualTo: true).snapshots().map(
          (snapshot) => _sortedNewestFirst(snapshot.docs),
        );
  }

  Stream<List<ServiceListing>> watchProviderServices(String providerId) {
    return _services.where('providerId', isEqualTo: providerId).snapshots().map(
          (snapshot) => _sortedNewestFirst(snapshot.docs),
        );
  }

  List<ServiceListing> _sortedNewestFirst(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final list = docs.map(ServiceListingModel.fromDoc).toList();
    list.sort((a, b) {
      // Pending server timestamps are null; treat them as "just now".
      final aTime = a.createdAt ?? DateTime.now();
      final bTime = b.createdAt ?? DateTime.now();
      return bTime.compareTo(aTime);
    });
    return list;
  }

  Future<void> saveService(ServiceListing service) async {
    final data = ServiceListingModel.toMap(service);
    if (service.id.isEmpty) {
      await _services.add({...data, 'createdAt': FieldValue.serverTimestamp()});
    } else {
      await _services.doc(service.id).update(data);
    }
  }

  Future<void> setServiceActive(String id, bool isActive) =>
      _services.doc(id).update({'isActive': isActive});

  Future<void> deleteService(String id) => _services.doc(id).delete();

  Future<void> saveCategory(ServiceCategory category) async {
    final data = ServiceCategoryModel.toMap(category);
    if (category.id.isEmpty) {
      await _categories.add(data);
    } else {
      await _categories.doc(category.id).update(data);
    }
  }

  Future<void> deleteCategory(String id) => _categories.doc(id).delete();

  Future<void> seedDefaultCategories() async {
    final batch = _firestore.batch();
    for (final category in _defaultCategories) {
      batch.set(_categories.doc(), ServiceCategoryModel.toMap(category));
    }
    await batch.commit();
  }
}
