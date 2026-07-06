import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/di/providers.dart';
import 'datasources/github_releases_data_source.dart';
import 'repositories/app_update_repository_impl.dart';

part 'app_update_providers.g.dart';

@Riverpod(keepAlive: true)
GithubReleasesDataSource githubReleasesDataSource(Ref ref) =>
    GithubReleasesDataSource(ref.watch(githubApiDioProvider));

@Riverpod(keepAlive: true)
AppUpdateRepositoryImpl concreteAppUpdateRepository(Ref ref) =>
    AppUpdateRepositoryImpl(ref.watch(githubReleasesDataSourceProvider));
