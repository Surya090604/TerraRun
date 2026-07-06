import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:terrarun/core/di/providers.dart';
import 'package:terrarun/core/utils/result.dart';
import 'package:terrarun/features/app_update/application/app_update_controller.dart';
import 'package:terrarun/features/app_update/application/app_update_state.dart';
import 'package:terrarun/features/app_update/domain/entities/app_release.dart';
import 'package:terrarun/features/app_update/domain/repositories/app_update_repository.dart';

class _FakeAppUpdateRepository implements AppUpdateRepository {
  _FakeAppUpdateRepository(this._release);

  final AppRelease? _release;

  @override
  Future<Result<AppRelease>> fetchLatestRelease() async {
    if (_release == null) {
      return const Result.failure(Failure.notFound('No release published yet.'));
    }
    return Result.success(_release);
  }
}

final _newerRelease = AppRelease(
  version: '99.0.0',
  releaseNotes: 'Big update',
  apkDownloadUrl: 'https://github.com/Surya090604/terrarun/releases/download/v99.0.0/app.apk',
  publishedAt: DateTime(2026, 1, 1),
);

void main() {
  setUp(() {
    // The installed "current" version for every test in this file — mocked
    // since package_info_plus reads real platform channels otherwise.
    PackageInfo.setMockInitialValues(
      appName: 'TerraRun',
      packageName: 'com.terrarun.app',
      version: '0.1.0',
      buildNumber: '1',
      buildSignature: '',
    );
    SharedPreferences.setMockInitialValues({});
  });

  Future<ProviderContainer> buildContainer(AppUpdateRepository repository) async {
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appUpdateRepositoryProvider.overrideWith((ref) => repository),
      ],
    );
    return container;
  }

  test('reports an update when the latest release is newer than installed', () async {
    final container = await buildContainer(_FakeAppUpdateRepository(_newerRelease));
    addTearDown(container.dispose);

    await Future<void>.delayed(Duration.zero);

    expect(container.read(appUpdateControllerProvider), AppUpdateState.updateAvailable(_newerRelease));
  });

  test('reports up to date when the latest release matches installed', () async {
    final sameVersionRelease = _newerRelease.copyWith(version: '0.1.0');
    final container = await buildContainer(_FakeAppUpdateRepository(sameVersionRelease));
    addTearDown(container.dispose);

    await Future<void>.delayed(Duration.zero);

    expect(container.read(appUpdateControllerProvider), const AppUpdateState.upToDate());
  });

  test('a failed check does not surface as an update prompt', () async {
    final container = await buildContainer(_FakeAppUpdateRepository(null));
    addTearDown(container.dispose);

    await Future<void>.delayed(Duration.zero);

    expect(container.read(appUpdateControllerProvider), const AppUpdateState.checkFailed());
  });

  test('dismissing an update version persists so it is not shown again', () async {
    final container = await buildContainer(_FakeAppUpdateRepository(_newerRelease));
    addTearDown(container.dispose);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(appUpdateControllerProvider), AppUpdateState.updateAvailable(_newerRelease));

    await container.read(appUpdateControllerProvider.notifier).dismiss(_newerRelease.version);

    expect(container.read(appUpdateControllerProvider), const AppUpdateState.upToDate());
  });
}
