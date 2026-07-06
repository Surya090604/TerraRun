import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';

/// The authenticated user, as the mobile app needs it. Mirrors
/// `UserProfileResponse` on the backend (see
/// backend/app/api/v1/schemas/auth.py) — keep these in sync manually for
/// now; a shared schema/codegen pipeline is a nice-to-have, not a Phase 1
/// blocker.
@freezed
abstract class AppUser with _$AppUser {
  const factory AppUser({
    required String id,
    required String username,
    required String displayName,
    String? avatarUrl,
    required int level,
    required int xp,
    required double totalDistanceMeters,
    required int totalRuns,
    required int territoryCount,
    required int currentStreakDays,
    required int longestStreakDays,
    DateTime? lastRunAt,
  }) = _AppUser;
}
