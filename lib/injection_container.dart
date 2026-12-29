import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/admin/data/datasources/admin_remote_data_source.dart';
import 'features/admin/data/repositories/admin_repository_impl.dart';
import 'features/admin/domain/repositories/admin_repository.dart';
import 'features/admin/domain/usecases/admin_usecases.dart';
import 'features/admin/presentation/providers/admin_provider.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/auth_usecases.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/bookings/data/datasources/booking_remote_data_source.dart';
import 'features/bookings/data/repositories/booking_repository_impl.dart';
import 'features/bookings/domain/repositories/booking_repository.dart';
import 'features/bookings/domain/usecases/booking_usecases.dart';
import 'features/bookings/presentation/providers/booking_provider.dart';
import 'features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'features/catalog/data/repositories/catalog_repository_impl.dart';
import 'features/catalog/domain/repositories/catalog_repository.dart';
import 'features/catalog/domain/usecases/catalog_usecases.dart';
import 'features/catalog/presentation/providers/catalog_provider.dart';
import 'features/catalog/presentation/providers/provider_services_provider.dart';
import 'features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'features/onboarding/domain/repositories/onboarding_repository.dart';
import 'features/onboarding/presentation/providers/onboarding_provider.dart';

/// Composition root: wires repositories → use cases → presentation providers.
///
/// The app only ever talks to the *domain* repository interfaces. Which
/// implementation is used is decided here, in one place:
/// * [InjectionContainer.firebase] – the real app (Firebase Auth + Firestore)
/// * the default constructor – any implementation, e.g. in-memory fakes in tests
class InjectionContainer {
  InjectionContainer({
    required this.authRepository,
    required this.catalogRepository,
    required this.bookingRepository,
    required this.adminRepository,
    required this.onboardingRepository,
    this.splashDuration = const Duration(milliseconds: 2200),
  });

  /// The production setup used by `main.dart`.
  factory InjectionContainer.firebase({required SharedPreferences prefs}) {
    final auth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;
    return InjectionContainer(
      authRepository: AuthRepositoryImpl(AuthRemoteDataSource(auth, firestore)),
      catalogRepository: CatalogRepositoryImpl(CatalogRemoteDataSource(firestore)),
      bookingRepository: BookingRepositoryImpl(BookingRemoteDataSource(firestore)),
      adminRepository: AdminRepositoryImpl(AdminRemoteDataSource(firestore)),
      onboardingRepository: OnboardingRepositoryImpl(prefs),
    );
  }

  final AuthRepository authRepository;
  final CatalogRepository catalogRepository;
  final BookingRepository bookingRepository;
  final AdminRepository adminRepository;
  final OnboardingRepository onboardingRepository;

  /// Minimum time the branded splash stays on screen.
  final Duration splashDuration;

  /// The app-wide provider tree.
  ///
  /// [AuthProvider] is the root; every other notifier is bound to the current
  /// user via `ProxyProvider`, so its streams start on sign-in and stop on
  /// sign-out.
  List<SingleChildWidget> providers() => [
        ChangeNotifierProvider<OnboardingProvider>(
          create: (_) => OnboardingProvider(
            onboardingRepository,
            splashDuration: splashDuration,
          ),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            watchSession: WatchSession(authRepository),
            signIn: SignIn(authRepository),
            registerUser: RegisterUser(authRepository),
            signOut: SignOut(authRepository),
            updateProfile: UpdateProfile(authRepository),
          ),
        ),
        ChangeNotifierProxyProvider<AuthProvider, CatalogProvider>(
          create: (_) => CatalogProvider(
            watchCategories: WatchCategories(catalogRepository),
            watchActiveServices: WatchActiveServices(catalogRepository),
            saveCategory: SaveCategory(catalogRepository),
            deleteCategory: DeleteCategory(catalogRepository),
            seedDefaultCategories: SeedDefaultCategories(catalogRepository),
          ),
          update: (_, auth, catalog) => catalog!..bind(auth.user),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ProviderServicesProvider>(
          create: (_) => ProviderServicesProvider(
            watchProviderServices: WatchProviderServices(catalogRepository),
            saveService: SaveService(catalogRepository),
            setServiceActive: SetServiceActive(catalogRepository),
            deleteService: DeleteService(catalogRepository),
          ),
          update: (_, auth, services) => services!..bind(auth.user),
        ),
        ChangeNotifierProxyProvider<AuthProvider, BookingProvider>(
          create: (_) => BookingProvider(
            watchBookings: WatchBookings(bookingRepository),
            createBooking: CreateBooking(bookingRepository),
            updateBookingStatus: UpdateBookingStatus(bookingRepository),
          ),
          update: (_, auth, bookings) => bookings!..bind(auth.user),
        ),
        ChangeNotifierProxyProvider<AuthProvider, AdminProvider>(
          create: (_) => AdminProvider(
            watchUsers: WatchUsers(adminRepository),
            setUserActive: SetUserActive(adminRepository),
            setProviderApproved: SetProviderApproved(adminRepository),
            countBookings: CountBookings(adminRepository),
          ),
          update: (_, auth, admin) => admin!..bind(auth.user),
        ),
      ];
}
