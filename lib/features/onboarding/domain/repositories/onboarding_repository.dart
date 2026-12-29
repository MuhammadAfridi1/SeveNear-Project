/// Remembers whether the first-run onboarding has been completed.
abstract class OnboardingRepository {
  bool get isCompleted;

  Future<void> markCompleted();
}
