import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../env/env.dart';
import '../storage/secure_token_storage.dart';

/// Builds the app's single `Dio` instance. Attaches the access token to
/// every request and transparently refreshes-and-retries once on a 401
/// instead of surfacing the failure to the caller. `onRefreshFailed` is
/// invoked (only) when the refresh itself fails — the caller (wired at the
/// app root, see `core/di/dio_provider.dart`) uses it to force a logout,
/// since at that point no valid session exists.
class DioClientFactory {
  static Dio create({
    required SecureTokenStorage tokenStorage,
    required Future<bool> Function() onRefreshToken,
    required Future<void> Function() onRefreshFailed,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: Env.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        contentType: 'application/json',
      ),
    );

    dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) async {
          // /auth/login and /auth/refresh don't need (and shouldn't send) a
          // possibly-stale access token.
          if (!options.path.contains('/auth/login') && !options.path.contains('/auth/refresh')) {
            final token = await tokenStorage.readAccessToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final isUnauthorized = error.response?.statusCode == 401;
          final alreadyRetried = error.requestOptions.extra['retried'] == true;

          if (isUnauthorized && !alreadyRetried) {
            final refreshed = await onRefreshToken();
            if (refreshed) {
              final retryOptions = error.requestOptions..extra['retried'] = true;
              final newToken = await tokenStorage.readAccessToken();
              retryOptions.headers['Authorization'] = 'Bearer $newToken';
              try {
                final response = await dio.fetch<dynamic>(retryOptions);
                return handler.resolve(response);
              } on DioException catch (retryError) {
                return handler.next(retryError);
              }
            } else {
              await onRefreshFailed();
            }
          }
          handler.next(error);
        },
      ),
    );

    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: false,
        requestBody: true,
        responseBody: false, // route/location data is sensitive — don't log bodies
        error: true,
      ),
    );

    return dio;
  }
}
