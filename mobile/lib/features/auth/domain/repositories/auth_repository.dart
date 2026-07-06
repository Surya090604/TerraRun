import '../../../../core/utils/result.dart';
import '../entities/app_user.dart';

enum AuthSignInMethod { google, apple }

abstract interface class AuthRepository {
  /// Runs the full sign-in flow: native Google/Apple sign-in via Firebase,
  /// exchange the resulting Firebase ID token for TerraRun tokens, persist
  /// them securely, and return the resulting profile.
  Future<Result<AppUser>> signIn(AuthSignInMethod method);

  /// True if a (not-yet-validated) refresh token exists on-device — used
  /// only to decide whether to attempt a silent session restore at splash.
  Future<bool> hasPersistedSession();

  /// Validates the persisted session against the backend and returns the
  /// current profile, or a failure if the session is no longer valid.
  Future<Result<AppUser>> restoreSession();

  Future<Result<AppUser>> fetchCurrentUser();

  Future<Result<void>> signOut();
}
