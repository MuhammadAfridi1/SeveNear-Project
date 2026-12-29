import '../entities/service_category.dart';
import '../entities/service_listing.dart';

/// Contract for the service catalogue (categories + services).
abstract class CatalogRepository {
  Stream<List<ServiceCategory>> watchCategories();

  /// Active services visible to customers.
  Stream<List<ServiceListing>> watchActiveServices();

  /// All services (active or not) owned by [providerId].
  Stream<List<ServiceListing>> watchProviderServices(String providerId);

  /// Creates the service when `service.id` is empty, otherwise updates it.
  Future<void> saveService(ServiceListing service);

  Future<void> setServiceActive(String serviceId, bool isActive);

  Future<void> deleteService(String serviceId);

  Future<void> saveCategory(ServiceCategory category);

  Future<void> deleteCategory(String categoryId);

  /// Inserts the default categories (used when the collection is empty).
  Future<void> seedDefaultCategories();
}
