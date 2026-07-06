import 'package:dio/dio.dart';

import '../../../../core/storage/secure_token_storage.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/firebase_auth_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required FirebaseAuthDataSource firebaseAuthDataSource,
    required SecureTokenStorage tokenStorage,
  })  : _remote = remoteDataSource,
        _firebase = firebaseAuthDataSource,
        _tokens = tokenStorage;

  final AuthRemoteDataSource _remote;
  final FirebaseAuthDataSource _firebase;
  final SecureTokenStorage _tokens;

  @override
  Future<Result<AppUser>> signIn(AuthSignInMethod method) async {
    try {
      final idToken = switch (method) {
        AuthSignInMethod.google => await _firebase.signInWithGoogle(),
        AuthSignInMethod.apple => await _firebase.signInWithApple(),
      };

      final loginResponse = await _remote.loginWithFirebaseIdToken(idToken);
      await _tokens.saveTokens(
        accessToken: loginResponse.tokens.accessToken,
        refreshToken: loginResponse.tokens.refreshToken,
      );
      return Result.success(loginResponse.user.toDomain());
    } on SignInCancelledException {
      return const Result.failure(Failure.unknown('Sign-in was cancelled.'));
    } on DioException catch (e) {
      return Result.failure(_mapDioError(e));
    } catch (e) {
      return Result.failure(Failure.unknown(e.toString()));
    }
  }

  @override
  Future<bool> hasPersistedSession() async {
    final refreshToken = await _tokens.readRefreshToken();
    return refreshToken != null;
  }

  @override
  Future<Result<AppUser>> restoreSession() => fetchCurrentUser();

  @override
  Future<Result<AppUser>> fetchCurrentUser() async {
    try {
      final dto = await _remote.fetchMe();
      return Result.success(dto.toDomain());
    } on DioException catch (e) {
      return Result.failure(_mapDioError(e));
    } catch (e) {
      return Result.failure(Failure.unknown(e.toString()));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      final refreshToken = await _tokens.readRefreshToken();
      if (refreshToken != null) {
        await _remote.logout(refreshToken);
      }
    } on DioException {
      // Best-effort server-side revocation — even if this call fails (e.g.
      // no connectivity), we still clear local tokens below so the device
      // is logged out from the user's perspective.
    } finally {
      await _firebase.signOut();
      await _tokens.clear();
    }
    return const Result.success(null);
  }

  Failure _mapDioError(DioException e) {
    final statusCode = e.response?.statusCode;
    final serverMessage = (e.response?.data is Map)
        ? (e.response?.data as Map)['message']?.toString()
        : null;

    if (statusCode == 401) return Failure.unauthorized(serverMessage ?? 'Session expired. Please log in again.');
    if (statusCode == 404) return Failure.notFound(serverMessage ?? 'Not found.');
    if (statusCode == 422) return Failure.validation(serverMessage ?? 'Invalid request.');
    if (statusCode != null && statusCode >= 500) return Failure.server(serverMessage ?? 'Server error.');
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const Failure.network('Could not reach TerraRun. Check your connection.');
    }
    return Failure.unknown(serverMessage ?? e.message ?? 'Unknown error.');
  }
}
