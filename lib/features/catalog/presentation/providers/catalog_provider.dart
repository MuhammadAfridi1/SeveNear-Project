import '../../../../core/utils/user_scoped_notifier.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/service_category.dart';
import '../../domain/entities/service_listing.dart';
import '../../domain/usecases/catalog_usecases.dart';

/// How the Explore list is ordered.
enum ServiceSort {
  newest('Newest first'),
  priceLowToHigh('Price: low to high'),
  priceHighToLow('Price: high to low');

  const ServiceSort(this.label);
  final String label;
}

/// Categories and the customer-facing service catalogue, plus the current
/// search / category filter / sort used by the Explore screen.
class CatalogProvider extends UserScopedNotifier {
  CatalogProvider({
    required this._watchCategories,
    required this._watchActiveServices,
    required this._saveCategory,
    required this._deleteCategory,
    required this._seedDefaultCategories,
  });

  final WatchCategories _watchCategories;
  final WatchActiveServices _watchActiveServices;
  final SaveCategory _saveCategory;
  final DeleteCategory _deleteCategory;
  final SeedDefaultCategories _seedDefaultCategories;

  List<ServiceCategory> _categories = const [];
  List<ServiceListing> _services = const [];
  bool _categoriesLoaded = false;
  bool _servicesLoaded = false;
  String? _error;

  String _query = '';
  String? _selectedCategoryId;
  ServiceSort _sort = ServiceSort.newest;

  List<ServiceCategory> get categories => _categories;
  List<ServiceListing> get services => _services;
  bool get isLoading => !_categoriesLoaded || !_servicesLoaded;
  String? get error => _error;
  String get query => _query;
  String? get selectedCategoryId => _selectedCategoryId;
  ServiceSort get sort => _sort;

  /// True when a search text or category filter is active.
  bool get hasFilters => _query.trim().isNotEmpty || _selectedCategoryId != null;

  /// Services after applying the search text, category chip and sort.
  List<ServiceListing> get filteredServices {
    final text = _query.trim().toLowerCase();
    final result = _services.where((service) {
      final matchesCategory =
          _selectedCategoryId == null || service.categoryId == _selectedCategoryId;
      final matchesText = text.isEmpty ||
          service.title.toLowerCase().contains(text) ||
          service.categoryName.toLowerCase().contains(text) ||
          service.city.toLowerCase().contains(text) ||
          service.providerName.toLowerCase().contains(text);
      return matchesCategory && matchesText;
    }).toList();

    switch (_sort) {
      case ServiceSort.newest:
        break; // Already newest first.
      case ServiceSort.priceLowToHigh:
        result.sort((a, b) => a.price.compareTo(b.price));
      case ServiceSort.priceHighToLow:
        result.sort((a, b) => b.price.compareTo(a.price));
    }
    return result;
  }

  /// Active services offered in [city].
  List<ServiceListing> servicesInCity(String city) =>
      _services.where((s) => s.city == city).toList();

  /// Other active services by the same provider.
  List<ServiceListing> moreFromProvider(ServiceListing service) => _services
      .where((s) => s.providerId == service.providerId && s.id != service.id)
      .toList();

  /// Number of active services in a category.
  int serviceCountIn(String categoryId) =>
      _services.where((s) => s.categoryId == categoryId).length;

  ServiceListing? serviceById(String id) {
    for (final service in _services) {
      if (service.id == id) return service;
    }
    return null;
  }

  ServiceCategory? categoryById(String id) {
    for (final category in _categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void selectCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSort(ServiceSort value) {
    _sort = value;
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _selectedCategoryId = null;
    notifyListeners();
  }

  @override
  void onBind(AppUser user) {
    track(_watchCategories().listen((data) {
      _categories = data;
      _categoriesLoaded = true;
      notifyListeners();
    }, onError: _onError));
    track(_watchActiveServices().listen((data) {
      _services = data;
      _servicesLoaded = true;
      notifyListeners();
    }, onError: _onError));
  }

  @override
  void onReset() {
    _categories = const [];
    _services = const [];
    _categoriesLoaded = false;
    _servicesLoaded = false;
    _error = null;
    _query = '';
    _selectedCategoryId = null;
    _sort = ServiceSort.newest;
  }

  void _onError(Object error) {
    _error = 'Could not load services. Check your connection and Firestore rules.';
    _categoriesLoaded = true;
    _servicesLoaded = true;
    notifyListeners();
  }

  // ---- Admin category management (each returns an error text or null) ----

  Future<String?> saveCategory(ServiceCategory category) =>
      guard(() => _saveCategory(category));

  Future<String?> deleteCategory(String id) =>
      guard(() => _deleteCategory(id));

  Future<String?> seedDefaults() => guard(_seedDefaultCategories.call);
}
