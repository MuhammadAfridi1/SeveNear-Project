import '../../../../core/utils/user_scoped_notifier.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/service_listing.dart';
import '../../domain/usecases/catalog_usecases.dart';

/// The signed-in provider's own services (create, edit, toggle, delete).
class ProviderServicesProvider extends UserScopedNotifier {
  ProviderServicesProvider({
    required WatchProviderServices watchProviderServices,
    required SaveService saveService,
    required SetServiceActive setServiceActive,
    required DeleteService deleteService,
  })  : _watch = watchProviderServices,
        _save = saveService,
        _setActive = setServiceActive,
        _delete = deleteService;

  final WatchProviderServices _watch;
  final SaveService _save;
  final SetServiceActive _setActive;
  final DeleteService _delete;

  List<ServiceListing> _services = const [];
  bool _loaded = false;

  List<ServiceListing> get services => _services;
  bool get isLoading => !_loaded;
  int get activeCount => _services.where((s) => s.isActive).length;

  @override
  void onBind(AppUser user) {
    if (!user.isProvider) return;
    track(_watch(user.uid).listen((data) {
      _services = data;
      _loaded = true;
      notifyListeners();
    }, onError: (_) {
      _loaded = true;
      notifyListeners();
    }));
  }

  @override
  void onReset() {
    _services = const [];
    _loaded = false;
  }

  Future<String?> save(ServiceListing service) => guard(() => _save(service));

  Future<String?> setActive(ServiceListing service, bool isActive) =>
      guard(() => _setActive(service.id, isActive));

  Future<String?> delete(ServiceListing service) =>
      guard(() => _delete(service.id));
}
