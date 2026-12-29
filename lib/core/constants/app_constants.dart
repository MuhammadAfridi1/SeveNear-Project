/// Application-wide constants (collection names, cities, defaults).
///
/// Keeping these in one place avoids "magic strings" scattered around the
/// data layer and the UI.
class AppConstants {
  AppConstants._();

  static const String appName = 'ServeNear';

  /// Cities offered in the registration / service forms.
  static const List<String> cities = [
    'Peshawar',
    'Islamabad',
    'Rawalpindi',
    'Lahore',
    'Karachi',
    'Abbottabad',
    'Faisalabad',
    'Multan',
  ];

  static const String defaultCity = 'Peshawar';

  /// Minimum length accepted for passwords (matches Firebase's own minimum).
  static const int minPasswordLength = 6;
}

/// Firestore collection names.
class FirestorePaths {
  FirestorePaths._();

  static const String users = 'users';
  static const String categories = 'categories';
  static const String services = 'services';
  static const String bookings = 'bookings';
}
