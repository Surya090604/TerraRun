import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/di/providers.dart';
import '../../../core/utils/semver.dart';
import '../domain/repositories/app_update_repository.dart';
import 'app_update_state.dart';

part 'app_update_controller.g.dart';

/// Overridden with the concrete implementation in `main.dart` — see
/// `features/app_update/data/app_update_providers.dart` for the wiring,
/// following the same pattern as `authRepositoryProvider`.
@Riverpod(keepAlive: true)
AppUpdateRepository appUpdateRepository(Ref ref) {
  throw UnimplementedError(
    'appUpdateRepositoryProvider must be overridden at app startup — see main.dart',
  );
}

const _dismissedVersionKey = 'terrarun_dismissed_update_version';

@Riverpod(keepAlive: true)
class AppUpdateController extends _$AppUpdateController {
  @override
  AppUpdateState build() {
    Future.microtask(_checkForUpdate);
    return const AppUpdateState.checking();
  }

  Future<void> _checkForUpdate() async {
    final result = await ref.read(appUpdateRepositoryProvider).fetchLatestRelease();

    state = await result.when(
      success: (release) async {
        final packageInfo = await PackageInfo.fromPlatform();
        final Semver current;
        final Semver latest;
        try {
          current = Semver.parse(packageInfo.version);
          latest = Semver.parse(release.version);
        } on FormatException {
          // Malformed version string somewhere — fail quiet rather than
          // false-positive an update prompt off garbage data.
          return const AppUpdateState.checkFailed();
        }

        if (!latest.isNewerThan(current)) {
          return const AppUpdateState.upToDate();
        }

        final prefs = ref.read(sharedPreferencesProvider);
        final dismissedVersion = prefs.getString(_dismissedVersionKey);
        if (dismissedVersion == release.version) {
          return const AppUpdateState.upToDate(); // user already said "not now" for this exact version
        }

        return AppUpdateState.updateAvailable(release);
      },
      failure: (_) async => const AppUpdateState.checkFailed(),
    );
  }

  Future<void> dismiss(String version) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_dismissedVersionKey, version);
    state = const AppUpdateState.upToDate();
  }
}
