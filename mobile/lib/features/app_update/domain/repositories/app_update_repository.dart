import '../../../../core/utils/result.dart';
import '../entities/app_release.dart';

abstract interface class AppUpdateRepository {
  Future<Result<AppRelease>> fetchLatestRelease();
}
