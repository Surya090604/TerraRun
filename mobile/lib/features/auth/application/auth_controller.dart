import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

part 'auth_controller.g.dart';

/// The app-wide auth state machine. Screens read `authControllerProvider`
/// for state and call methods on `.notifier` to trigger sign-in/sign-out —
/// they never talk to AuthRepository directly (that's the whole point of
/// the application/ layer).
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  AuthState build() {
    // Kick off the silent session-restore check as soon as the provider is
    // first read (app startup, from the splash screen).
    Future.microtask(_restoreSession);
    return const AuthState.checking();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<void> _restoreSession() async {
    final hasSession = await _repository.hasPersistedSession();
    if (!hasSession) {
      state = const AuthState.unauthenticated();
      return;
    }

    final result = await _repository.restoreSession();
    state = result.when(
      success: AuthState.authenticated,
      failure: (_) => const AuthState.unauthenticated(),
    );
  }

  Future<void> signIn(AuthSignInMethod method) async {
    state = const AuthState.signingIn();
    final result = await _repository.signIn(method);
    state = result.when(
      success: AuthState.authenticated,
      failure: (failure) => AuthState.error(
        failure.when(
          network: (m) => m,
          unauthorized: (m) => m,
          notFound: (m) => m,
          validation: (m) => m,
          server: (m) => m,
          unknown: (m) => m,
        ),
      ),
    );
  }

  Future<void> signOut() async {
    await _repository.signOut();
    state = const AuthState.unauthenticated();
  }
}

/// Placeholder provider reference resolved by the DI wiring in
/// core/di/providers.dart, which overrides this with the real
/// AuthRepositoryImpl (constructed from Dio/Firebase/SecureTokenStorage).
/// Declared here (not in core/di) so this file has no import cycle back to
/// the composition root.
@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  throw UnimplementedError(
    'authRepositoryProvider must be overridden at app startup — see core/di/providers.dart',
  );
}
