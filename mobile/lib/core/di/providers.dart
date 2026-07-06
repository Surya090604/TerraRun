import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../env/env.dart';
import '../network/dio_client.dart';
import '../storage/secure_token_storage.dart';

part 'providers.g.dart';

/// Overridden in `main.dart` with the real instance obtained via
/// `await SharedPreferences.getInstance()` *before* `runApp` — this lets
/// synchronous Riverpod `Notifier.build()` methods (e.g.
/// `OnboardingController`) read prefs without themselves being async.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main.dart before runApp().');
}

/// Composition root for infrastructure-level dependencies that don't belong
/// to any single feature (secure storage, the shared Dio client). Feature
/// repositories (e.g. `authRepositoryProvider`) are declared inside their
/// feature and overridden with the concrete implementation in
/// `main.dart`'s `ProviderScope(overrides: [...])` — that's what actually
/// wires everything together at app startup.

@Riverpod(keepAlive: true)
SecureTokenStorage secureTokenStorage(Ref ref) => SecureTokenStorage();

/// A bare Dio instance with no auth interceptor — used only to call
/// `/auth/refresh` itself, so the refresh call can never recursively
/// trigger another refresh attempt.
@Riverpod(keepAlive: true)
Dio refreshDio(Ref ref) => Dio(BaseOptions(baseUrl: Env.apiBaseUrl));

/// Separate from [dioProvider] on purpose: this one talks to
/// `api.github.com` (a different host entirely) for the update-checker
/// feature, and must never carry our own API's Authorization header or
/// hit our refresh-token interceptor.
@Riverpod(keepAlive: true)
Dio githubApiDio(Ref ref) => Dio(
      BaseOptions(
        baseUrl: 'https://api.github.com',
        headers: const {'Accept': 'application/vnd.github+json'},
        connectTimeout: const Duration(seconds: 10),
      ),
    );

@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final tokenStorage = ref.watch(secureTokenStorageProvider);
  final refreshDio = ref.watch(refreshDioProvider);

  return DioClientFactory.create(
    tokenStorage: tokenStorage,
    onRefreshToken: () async {
      final refreshToken = await tokenStorage.readRefreshToken();
      if (refreshToken == null) return false;
      try {
        final response = await refreshDio.post<Map<String, dynamic>>(
          '/auth/refresh',
          data: {'refresh_token': refreshToken},
        );
        final data = response.data!;
        await tokenStorage.saveTokens(
          accessToken: data['access_token'] as String,
          refreshToken: data['refresh_token'] as String,
        );
        return true;
      } on DioException {
        return false;
      }
    },
    onRefreshFailed: () async {
      await tokenStorage.clear();
      // The auth controller's own state will reconcile to "unauthenticated"
      // the next time it hits a 401 / on next app resume. We deliberately
      // don't import the auth feature here to avoid a core -> feature
      // dependency; core/router's redirect handles the rest.
    },
  );
}
