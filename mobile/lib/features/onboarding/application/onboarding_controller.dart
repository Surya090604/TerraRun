import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/di/providers.dart';

part 'onboarding_controller.g.dart';

/// Whether the user has ever completed the onboarding carousel. Persisted
/// locally (not per-account) — onboarding is a one-time, device-level
/// introduction to the app, not tied to a specific logged-in user.
@Riverpod(keepAlive: true)
class OnboardingController extends _$OnboardingController {
  static const _prefsKey = 'terrarun_has_completed_onboarding';

  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(_prefsKey) ?? false;
  }

  Future<void> completeOnboarding() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_prefsKey, true);
    state = true;
  }
}
