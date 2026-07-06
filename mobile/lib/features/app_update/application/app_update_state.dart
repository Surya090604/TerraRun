import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/entities/app_release.dart';

part 'app_update_state.freezed.dart';

@freezed
sealed class AppUpdateState with _$AppUpdateState {
  const factory AppUpdateState.checking() = AppUpdateChecking;
  const factory AppUpdateState.upToDate() = AppUpdateUpToDate;
  const factory AppUpdateState.updateAvailable(AppRelease release) = AppUpdateAvailable;

  /// The check itself failed (no network, GitHub unreachable, no release
  /// published yet, etc). Deliberately not surfaced as an error banner —
  /// failing to *check* for an update is not something worth interrupting
  /// the user over; we just quietly try again next app open.
  const factory AppUpdateState.checkFailed() = AppUpdateCheckFailed;
}
