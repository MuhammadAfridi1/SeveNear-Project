import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/pages/account_list_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/admin/presentation/pages/manage_categories_page.dart';
import '../../features/auth/domain/entities/app_user.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/catalog/domain/entities/service_listing.dart';
import '../../features/customer/presentation/pages/booking_form_page.dart';
import '../../features/customer/presentation/pages/customer_home_page.dart';
import '../../features/customer/presentation/pages/explore_page.dart';
import '../../features/customer/presentation/pages/my_bookings_page.dart';
import '../../features/customer/presentation/pages/service_details_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/onboarding/presentation/providers/onboarding_provider.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/provider/presentation/pages/booking_requests_page.dart';
import '../../features/provider/presentation/pages/manage_services_page.dart';
import '../../features/provider/presentation/pages/provider_dashboard_page.dart';
import '../../features/provider/presentation/pages/service_form_page.dart';
import '../../features/shell/role_shell.dart';
import 'app_routes.dart';

/// Builds the app's [GoRouter].
///
/// Navigation is role-aware: [AuthProvider] changes re-run [_redirect], which
/// sends signed-out users to the welcome flow and signed-in users to their
/// role's home, and blocks access to other roles' areas.
GoRouter createRouter(AuthProvider auth, OnboardingProvider onboarding) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: _NavigationStateListenable(auth, onboarding),
    redirect: (context, state) =>
        _redirect(auth, onboarding, state.matchedLocation),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, _) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, _) => const WelcomePage(),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginPage()),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, _) => const RegisterPage(),
      ),

      // ---- Customer area ----
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) =>
            RoleShell(shell: shell, tabs: ShellTabs.customer),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const CustomerHomePage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.explore,
              builder: (_, _) => const ExplorePage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.bookings,
              builder: (_, _) => const MyBookingsPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (_, _) => const ProfilePage(),
            ),
          ]),
        ],
      ),
      GoRoute(
        path: '${AppRoutes.serviceDetailsBase}/:id',
        builder: (_, state) =>
            ServiceDetailsPage(serviceId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '${AppRoutes.bookBase}/:id',
        builder: (_, state) =>
            BookingFormPage(serviceId: state.pathParameters['id']!),
      ),

      // ---- Provider area ----
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) =>
            RoleShell(shell: shell, tabs: ShellTabs.provider),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.providerHome,
              builder: (_, _) => const ProviderDashboardPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.providerServices,
              builder: (_, _) => const ManageServicesPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.providerRequests,
              builder: (_, _) => const BookingRequestsPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.providerProfile,
              builder: (_, _) => const ProfilePage(),
            ),
          ]),
        ],
      ),
      GoRoute(
        path: AppRoutes.providerServiceForm,
        builder: (_, state) =>
            ServiceFormPage(existing: state.extra as ServiceListing?),
      ),

      // ---- Admin area ----
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) =>
            RoleShell(shell: shell, tabs: ShellTabs.admin),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.adminHome,
              builder: (_, _) => const AdminDashboardPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.adminProviders,
              builder: (_, _) =>
                  const AccountListPage(mode: AccountListMode.providers),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.adminCategories,
              builder: (_, _) => const ManageCategoriesPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.adminUsers,
              builder: (_, _) =>
                  const AccountListPage(mode: AccountListMode.users),
            ),
          ]),
        ],
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (context, _) => ProfilePage(
          onBack: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.adminHome),
        ),
      ),
    ],
  );
}

/// Tells the router to re-check [_redirect] only when something that affects
/// *where the user may go* changes: signed in / out, role, splash and
/// onboarding.
///
/// Listening to [AuthProvider] directly would also fire on unrelated profile
/// updates (name, approval…), and go_router would then re-open screens the
/// user had already closed.
class _NavigationStateListenable extends ChangeNotifier {
  _NavigationStateListenable(this._auth, this._onboarding) {
    _last = _snapshot();
    _auth.addListener(_onChange);
    _onboarding.addListener(_onChange);
  }

  final AuthProvider _auth;
  final OnboardingProvider _onboarding;
  late String _last;

  String _snapshot() => [
        _auth.status,
        _auth.user?.uid,
        _auth.user?.role,
        _onboarding.splashDone,
        _onboarding.isCompleted,
      ].join('|');

  void _onChange() {
    final now = _snapshot();
    if (now == _last) return;
    _last = now;
    notifyListeners();
  }
}

const _publicRoutes = {
  AppRoutes.welcome,
  AppRoutes.login,
  AppRoutes.register,
};

/// Central access-control rules for every navigation.
String? _redirect(
  AuthProvider auth,
  OnboardingProvider onboarding,
  String location,
) {
  // Splash stays up until Firebase restores the session AND the minimum
  // branded splash time has passed.
  if (auth.status == AuthStatus.unknown || !onboarding.splashDone) {
    return location == AppRoutes.splash ? null : AppRoutes.splash;
  }

  final user = auth.user;
  if (user == null) {
    // First launch: splash → onboarding → welcome.
    if (!onboarding.isCompleted) {
      return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
    }
    return _publicRoutes.contains(location) ? null : AppRoutes.welcome;
  }

  final home = _homeFor(user.role);
  if (location == AppRoutes.splash ||
      location == AppRoutes.onboarding ||
      _publicRoutes.contains(location)) {
    return home;
  }
  return _isAllowed(user.role, location) ? null : home;
}

String _homeFor(UserRole role) => switch (role) {
      UserRole.customer => AppRoutes.home,
      UserRole.provider => AppRoutes.providerHome,
      UserRole.admin => AppRoutes.adminHome,
    };

bool _isAllowed(UserRole role, String location) {
  bool under(String base) => location == base || location.startsWith('$base/');
  return switch (role) {
    UserRole.customer => under(AppRoutes.home) ||
        under(AppRoutes.explore) ||
        under(AppRoutes.bookings) ||
        under(AppRoutes.profile) ||
        under(AppRoutes.serviceDetailsBase) ||
        under(AppRoutes.bookBase),
    UserRole.provider => under(AppRoutes.providerHome),
    UserRole.admin => under(AppRoutes.adminHome) || under(AppRoutes.account),
  };
}
