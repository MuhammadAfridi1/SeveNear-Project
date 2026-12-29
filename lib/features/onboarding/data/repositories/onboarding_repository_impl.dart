import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/onboarding_repository.dart';

/// [OnboardingRepository] persisted with `shared_preferences`.
class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._prefs);

  static const _key = 'onboarding_completed';

  final SharedPreferences _prefs;

  @override
  bool get isCompleted => _prefs.getBool(_key) ?? false;

  @override
  Future<void> markCompleted() => _prefs.setBool(_key, true);
}
