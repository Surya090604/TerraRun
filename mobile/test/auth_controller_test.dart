import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terrarun/core/utils/result.dart';
import 'package:terrarun/features/auth/application/auth_controller.dart';
import 'package:terrarun/features/auth/application/auth_state.dart';
import 'package:terrarun/features/auth/domain/entities/app_user.dart';
import 'package:terrarun/features/auth/domain/repositories/auth_repository.dart';

const _testUser = AppUser(
  id: 'user-1',
  username: 'janer',
  displayName: 'Jane Runner',
  level: 1,
  xp: 0,
  totalDistanceMeters: 0,
  totalRuns: 0,
  territoryCount: 0,
  currentStreakDays: 0,
  longestStreakDays: 0,
);

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.hasSession = false, this.signInShouldSucceed = true});

  final bool hasSession;
  final bool signInShouldSucceed;

  @override
  Future<bool> hasPersistedSession() async => hasSession;

  @override
  Future<Result<AppUser>> restoreSession() async => const Result.success(_testUser);

  @override
  Future<Result<AppUser>> fetchCurrentUser() async => const Result.success(_testUser);

  @override
  Future<Result<AppUser>> signIn(AuthSignInMethod method) async {
    if (signInShouldSucceed) {
      return const Result.success(_testUser);
    }
    return const Result.failure(Failure.unauthorized('Sign-in failed.'));
  }

  @override
  Future<Result<void>> signOut() async => const Result.success(null);
}

void main() {
  test('starts unauthenticated when no session is persisted', () async {
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWith((ref) => _FakeAuthRepository(hasSession: false))],
    );
    addTearDown(container.dispose);

    expect(container.read(authControllerProvider), const AuthState.checking());

    // The session-restore check runs as a microtask from build().
    await Future<void>.delayed(Duration.zero);
    expect(container.read(authControllerProvider), const AuthState.unauthenticated());
  });

  test('restores an authenticated session when one is persisted', () async {
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWith((ref) => _FakeAuthRepository(hasSession: true))],
    );
    addTearDown(container.dispose);

    await Future<void>.delayed(Duration.zero);
    expect(container.read(authControllerProvider), const AuthState.authenticated(_testUser));
  });

  test('signIn success transitions to authenticated', () async {
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWith((ref) => _FakeAuthRepository(hasSession: false))],
    );
    addTearDown(container.dispose);
    await Future<void>.delayed(Duration.zero);

    await container.read(authControllerProvider.notifier).signIn(AuthSignInMethod.google);

    expect(container.read(authControllerProvider), const AuthState.authenticated(_testUser));
  });

  test('signIn failure surfaces an AuthState.error with the failure message', () async {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWith((ref) => _FakeAuthRepository(hasSession: false, signInShouldSucceed: false)),
      ],
    );
    addTearDown(container.dispose);
    await Future<void>.delayed(Duration.zero);

    await container.read(authControllerProvider.notifier).signIn(AuthSignInMethod.google);

    expect(container.read(authControllerProvider), const AuthState.error('Sign-in failed.'));
  });

  test('signOut resets state to unauthenticated', () async {
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWith((ref) => _FakeAuthRepository(hasSession: true))],
    );
    addTearDown(container.dispose);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(authControllerProvider), const AuthState.authenticated(_testUser));

    await container.read(authControllerProvider.notifier).signOut();

    expect(container.read(authControllerProvider), const AuthState.unauthenticated());
  });
}
