import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../tagihan/data/models/tagihan_model.dart';
import '../../../tagihan/domain/entities/tagihan.dart';
import '../models/schedule_data_model.dart';
import '../../domain/entities/schedule_data.dart';
import '../../domain/repositories/laporan_repository.dart';

class LaporanRepositoryImpl implements LaporanRepository {
  final ApiClient apiClient;

  LaporanRepositoryImpl({required this.apiClient});

  @override
  TaskEither<Failure, ScheduleData> getSchedule({
    String? search,
    String? status,
  }) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Laporan', 'getSchedule', {'search': search, 'status': status});
        
        final queryParams = <String, dynamic>{};
        if (search != null) queryParams['search'] = search;
        if (status != null) queryParams['status'] = status;

        final response = await apiClient.get(
          ApiEndpoints.laporanSchedule,
          queryParameters: queryParams,
        );

        final result = ScheduleDataModel.fromJson(response.data);
        AppLogger.repository('Laporan', 'getSchedule success', {
          'registrasis': result.registrasis.length,
        });
        return result;
      },
      (error, stackTrace) {
        AppLogger.error('Laporan.getSchedule failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, List<Tagihan>> getReport({
    String? search,
  }) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Laporan', 'getReport', {'search': search});
        
        final queryParams = <String, dynamic>{};
        if (search != null) queryParams['search'] = search;

        final response = await apiClient.get(
          ApiEndpoints.laporanReport,
          queryParameters: queryParams,
        );

        final List<dynamic> list = response.data['tagihans'] ?? [];
        final result = list
            .map((e) => TagihanModel.fromJson(e as Map<String, dynamic>))
            .toList();
        
        AppLogger.repository('Laporan', 'getReport success', {'tagihans': result.length});
        return result;
      },
      (error, stackTrace) {
        AppLogger.error('Laporan.getReport failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }
}
