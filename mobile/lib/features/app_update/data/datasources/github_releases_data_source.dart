import 'package:dio/dio.dart';

import '../../domain/entities/app_release.dart';

/// TerraRun's own repo — hardcoded rather than configurable, since this is
/// specifically about checking *this* app's releases, not a general GitHub
/// client. If the repo ever moves, this is the one line to change.
const _owner = 'Surya090604';
const _repo = 'terrarun';

/// Wraps the public, unauthenticated GitHub Releases API. No GitHub token
/// needed for reading public release data, and at TerraRun's expected
/// request volume (once per app open, per user) there's no realistic risk
/// of hitting GitHub's anonymous rate limit (60 requests/hour *per IP*, and
/// this is a per-device check hitting from many different IPs, not a
/// shared server hammering the API).
class GithubReleasesDataSource {
  GithubReleasesDataSource(this._dio);

  final Dio _dio;

  Future<AppRelease> fetchLatestRelease() async {
    final response = await _dio.get<Map<String, dynamic>>('/repos/$_owner/$_repo/releases/latest');
    final json = response.data!;

    final tagName = json['tag_name'] as String;
    final version = tagName.startsWith('v') ? tagName.substring(1) : tagName;

    final assets = (json['assets'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final apkAsset = assets.firstWhere(
      (asset) => (asset['name'] as String).toLowerCase().endsWith('.apk'),
      orElse: () => throw StateError('Release $tagName has no .apk asset attached.'),
    );

    return AppRelease(
      version: version,
      releaseNotes: json['body'] as String? ?? '',
      apkDownloadUrl: apkAsset['browser_download_url'] as String,
      publishedAt: DateTime.parse(json['published_at'] as String),
    );
  }
}
