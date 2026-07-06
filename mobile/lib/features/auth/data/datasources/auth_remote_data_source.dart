import 'package:dio/dio.dart';

import '../models/login_response_dto.dart';
import '../models/user_dto.dart';

/// Thin wrapper around the `/auth/*` and `/users/me` endpoints. No business
/// logic here — that lives in AuthRepositoryImpl / AuthController. This
/// class only knows how to shape HTTP requests and parse responses.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<LoginResponseDto> loginWithFirebaseIdToken(String idToken, {String? deviceName}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'id_token': idToken, 'device_name': deviceName},
    );
    return LoginResponseDto.fromJson(response.data!);
  }

  Future<TokenPairDto> refresh(String refreshToken) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: {'refresh_token': refreshToken},
    );
    return TokenPairDto.fromJson(response.data!);
  }

  Future<void> logout(String refreshToken) async {
    await _dio.post<void>('/auth/logout', data: {'refresh_token': refreshToken});
  }

  Future<UserDto> fetchMe() async {
    final response = await _dio.get<Map<String, dynamic>>('/users/me');
    return UserDto.fromJson(response.data!);
  }
}
