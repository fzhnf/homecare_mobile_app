import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  TaskEither<Failure, DashboardStats> getDashboardStats() {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Dashboard', 'getStats');
        final response = await apiClient.get('/dashboard');
        final result = DashboardStats.fromJson(
          response.data as Map<String, dynamic>,
        );
        AppLogger.repository('Dashboard', 'getStats success', {
          'totalPasien': result.totalPasien,
          'registrasiHariIni': result.registrasiHariIni,
        });
        return result;
      },
      (error, stackTrace) {
        AppLogger.error('Dashboard.getStats failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }
}
