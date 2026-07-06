import 'package:json_annotation/json_annotation.dart';

import 'user_dto.dart';

part 'login_response_dto.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class TokenPairDto {
  TokenPairDto({required this.accessToken, required this.refreshToken, this.tokenType = 'bearer'});

  factory TokenPairDto.fromJson(Map<String, dynamic> json) => _$TokenPairDtoFromJson(json);

  final String accessToken;
  final String refreshToken;
  final String tokenType;

  Map<String, dynamic> toJson() => _$TokenPairDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class LoginResponseDto {
  LoginResponseDto({required this.user, required this.tokens, required this.isNewUser});

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) => _$LoginResponseDtoFromJson(json);

  final UserDto user;
  final TokenPairDto tokens;
  final bool isNewUser;

  Map<String, dynamic> toJson() => _$LoginResponseDtoToJson(this);
}
