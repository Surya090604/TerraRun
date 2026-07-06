import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/application/auth_state.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/onboarding/application/onboarding_controller.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';

part 'app_router.g.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const home = '/home';
}

@Riverpod(keepAlive: true)
GoRouter goRouter(Ref ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    // Automatic screen-view tracking for Firebase Analytics — every
    // GoRoute push/pop is reported with no per-screen instrumentation
    // needed.
    observers: [FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance)],
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(path: AppRoutes.onboarding, builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(path: AppRoutes.home, builder: (context, state) => const HomeScreen()),
    ],
    // Single source of truth for navigation gating — no screen should ever
    // manually push to /login or /home based on its own auth check.
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final hasCompletedOnboarding = ref.read(onboardingControllerProvider);
      final currentPath = state.matchedLocation;

      final isCheckingAuth = authState is AuthChecking;
      final isAuthenticated = authState is AuthAuthenticated;

      if (isCheckingAuth) {
        return currentPath == AppRoutes.splash ? null : AppRoutes.splash;
      }

      if (!hasCompletedOnboarding) {
        return currentPath == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }

      if (!isAuthenticated) {
        return currentPath == AppRoutes.login ? null : AppRoutes.login;
      }

      // Authenticated and onboarded — don't allow sitting on splash/login/onboarding.
      final blockedNowAuthenticated = {AppRoutes.splash, AppRoutes.login, AppRoutes.onboarding};
      if (blockedNowAuthenticated.contains(currentPath)) {
        return AppRoutes.home;
      }

      return null;
    },
    refreshListenable: GoRouterRefreshStream(ref),
  );
}

/// Bridges Riverpod state changes to GoRouter's `Listenable`-based refresh
/// mechanism, so a login/logout immediately re-runs `redirect` without
/// requiring a manual `context.go(...)` from the triggering widget.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Ref ref) {
    ref.listen(authControllerProvider, (_, __) => notifyListeners());
    ref.listen(onboardingControllerProvider, (_, __) => notifyListeners());
  }
}
