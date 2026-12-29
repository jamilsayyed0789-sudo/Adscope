/// Interface for persisting non-sensitive onboarding completion state.
///
/// Only stores boolean/progress flags (never credentials or sensitive tokens).
abstract interface class OnboardingPersistenceService {
  Future<bool> hasCompletedOnboarding();
  Future<void> markOnboardingCompleted();
  Future<void> resetOnboarding();
}

/// Safe in-memory implementation ready to swap with SharedPreferences.
class InMemoryOnboardingPersistenceService
    implements OnboardingPersistenceService {
  InMemoryOnboardingPersistenceService({bool initialCompleted = false})
      : _completed = initialCompleted;

  bool _completed;

  @override
  Future<bool> hasCompletedOnboarding() async => _completed;

  @override
  Future<void> markOnboardingCompleted() async {
    _completed = true;
  }

  @override
  Future<void> resetOnboarding() async {
    _completed = false;
  }
}
