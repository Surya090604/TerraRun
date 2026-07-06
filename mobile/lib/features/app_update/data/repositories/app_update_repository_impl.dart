import 'package:dio/dio.dart';

import '../../../../core/utils/result.dart';
import '../../domain/entities/app_release.dart';
import '../../domain/repositories/app_update_repository.dart';
import '../datasources/github_releases_data_source.dart';

class AppUpdateRepositoryImpl implements AppUpdateRepository {
  AppUpdateRepositoryImpl(this._dataSource);

  final GithubReleasesDataSource _dataSource;

  @override
  Future<Result<AppRelease>> fetchLatestRelease() async {
    try {
      final release = await _dataSource.fetchLatestRelease();
      return Result.success(release);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 404) {
        // No release published yet — not an error the user needs to see.
        return const Result.failure(Failure.notFound('No release published yet.'));
      }
      return Result.failure(Failure.network(e.message ?? 'Could not check for updates.'));
    } catch (e) {
      return Result.failure(Failure.unknown(e.toString()));
    }
  }
}
