import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_release.freezed.dart';

/// A GitHub Release, as much of it as the update-checker cares about.
@freezed
abstract class AppRelease with _$AppRelease {
  const factory AppRelease({
    /// The tag name with any leading "v" stripped, e.g. "0.2.0".
    required String version,
    required String releaseNotes,
    /// Direct download URL for the release APK asset.
    required String apkDownloadUrl,
    required DateTime publishedAt,
  }) = _AppRelease;
}
