import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/app_user.dart';

part 'user_dto.g.dart';

/// Wire model for `GET /users/me` and the `user` field of
/// `POST /auth/login`. Field names use snake_case to match the backend's
/// Pydantic schemas directly — `json_serializable`'s `fieldRename` handles
/// the camelCase conversion so the Dart side stays idiomatic.
@JsonSerializable(fieldRename: FieldRename.snake)
class UserDto {
  UserDto({
    required this.id,
    required this.username,
    required this.displayName,
    this.avatarUrl,
    required this.level,
    required this.xp,
    required this.totalDistanceMeters,
    required this.totalRuns,
    required this.territoryCount,
    required this.currentStreakDays,
    required this.longestStreakDays,
    this.lastRunAt,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) => _$UserDtoFromJson(json);

  final String id;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final int level;
  final int xp;
  final double totalDistanceMeters;
  final int totalRuns;
  final int territoryCount;
  final int currentStreakDays;
  final int longestStreakDays;
  final DateTime? lastRunAt;

  Map<String, dynamic> toJson() => _$UserDtoToJson(this);

  AppUser toDomain() => AppUser(
        id: id,
        username: username,
        displayName: displayName,
        avatarUrl: avatarUrl,
        level: level,
        xp: xp,
        totalDistanceMeters: totalDistanceMeters,
        totalRuns: totalRuns,
        territoryCount: territoryCount,
        currentStreakDays: currentStreakDays,
        longestStreakDays: longestStreakDays,
        lastRunAt: lastRunAt,
      );
}
