/// Central place for route paths so screens never hard-code strings.
class AppRoutes {
  AppRoutes._();

  // Entry / authentication
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';

  // Customer
  static const home = '/home';
  static const explore = '/explore';
  static const bookings = '/bookings';
  static const profile = '/profile';
  static const serviceDetailsBase = '/service';
  static const bookBase = '/book';

  // Provider
  static const providerHome = '/provider';
  static const providerServices = '/provider/services';
  static const providerRequests = '/provider/requests';
  static const providerProfile = '/provider/profile';
  static const providerServiceForm = '/provider/service-form';

  // Admin
  static const adminHome = '/admin';
  static const adminProviders = '/admin/providers';
  static const adminCategories = '/admin/categories';
  static const adminUsers = '/admin/users';
  static const account = '/account';

  static String serviceDetails(String id) => '$serviceDetailsBase/$id';
  static String book(String serviceId) => '$bookBase/$serviceId';
}
