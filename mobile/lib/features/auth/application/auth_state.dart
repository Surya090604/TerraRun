import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/entities/app_user.dart';

part 'auth_state.freezed.dart';

/// The single source of truth for "is anyone logged in, and who". GoRouter's
/// redirect logic (core/router/app_router.dart) reads this directly to
/// decide between splash/onboarding/login/home.
@freezed
sealed class AuthState with _$AuthState {
  /// App just launched — we haven't checked for a persisted session yet.
  const factory AuthState.checking() = AuthChecking;

  const factory AuthState.unauthenticated() = AuthUnauthenticated;

  const factory AuthState.signingIn() = AuthSigningIn;

  const factory AuthState.authenticated(AppUser user) = AuthAuthenticated;

  const factory AuthState.error(String message) = AuthError;
}
