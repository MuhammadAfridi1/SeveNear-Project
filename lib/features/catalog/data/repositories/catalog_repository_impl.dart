import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/service_category.dart';
import '../../domain/entities/service_listing.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_remote_data_source.dart';

/// Firestore-backed [CatalogRepository].
class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl(this._remote);

  final CatalogRemoteDataSource _remote;

  @override
  Stream<List<ServiceCategory>> watchCategories() => _remote.watchCategories();

  @override
  Stream<List<ServiceListing>> watchActiveServices() =>
      _remote.watchActiveServices();

  @override
  Stream<List<ServiceListing>> watchProviderServices(String providerId) =>
      _remote.watchProviderServices(providerId);

  @override
  Future<void> saveService(ServiceListing service) =>
      _guard(() => _remote.saveService(service));

  @override
  Future<void> setServiceActive(String serviceId, bool isActive) =>
      _guard(() => _remote.setServiceActive(serviceId, isActive));

  @override
  Future<void> deleteService(String serviceId) =>
      _guard(() => _remote.deleteService(serviceId));

  @override
  Future<void> saveCategory(ServiceCategory category) =>
      _guard(() => _remote.saveCategory(category));

  @override
  Future<void> deleteCategory(String categoryId) =>
      _guard(() => _remote.deleteCategory(categoryId));

  @override
  Future<void> seedDefaultCategories() => _guard(_remote.seedDefaultCategories);

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw AppException.from(error);
    }
  }
}
