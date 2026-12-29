import '../entities/service_category.dart';
import '../entities/service_listing.dart';
import '../repositories/catalog_repository.dart';

class WatchCategories {
  const WatchCategories(this._repository);
  final CatalogRepository _repository;

  Stream<List<ServiceCategory>> call() => _repository.watchCategories();
}

class WatchActiveServices {
  const WatchActiveServices(this._repository);
  final CatalogRepository _repository;

  Stream<List<ServiceListing>> call() => _repository.watchActiveServices();
}

class WatchProviderServices {
  const WatchProviderServices(this._repository);
  final CatalogRepository _repository;

  Stream<List<ServiceListing>> call(String providerId) =>
      _repository.watchProviderServices(providerId);
}

class SaveService {
  const SaveService(this._repository);
  final CatalogRepository _repository;

  Future<void> call(ServiceListing service) => _repository.saveService(service);
}

class SetServiceActive {
  const SetServiceActive(this._repository);
  final CatalogRepository _repository;

  Future<void> call(String id, bool isActive) =>
      _repository.setServiceActive(id, isActive);
}

class DeleteService {
  const DeleteService(this._repository);
  final CatalogRepository _repository;

  Future<void> call(String id) => _repository.deleteService(id);
}

class SaveCategory {
  const SaveCategory(this._repository);
  final CatalogRepository _repository;

  Future<void> call(ServiceCategory category) =>
      _repository.saveCategory(category);
}

class DeleteCategory {
  const DeleteCategory(this._repository);
  final CatalogRepository _repository;

  Future<void> call(String id) => _repository.deleteCategory(id);
}

class SeedDefaultCategories {
  const SeedDefaultCategories(this._repository);
  final CatalogRepository _repository;

  Future<void> call() => _repository.seedDefaultCategories();
}
