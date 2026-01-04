import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/icd_model.dart';
import '../../domain/entities/icd.dart';
import '../../domain/repositories/icd_repository.dart';

class IcdRepositoryImpl implements IcdRepository {
  IcdRepositoryImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  TaskEither<Failure, List<Icd>> searchIcd(String query) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('ICD', 'search', {'query': query});
        final response = await apiClient.get(
          '/icd',
          queryParameters: {'search': query, 'per_page': 20},
        );

        final responseData = response.data as Map<String, dynamic>;
        final dataList =
            responseData['data'] as List<dynamic>? ??
            responseData['icd'] as List<dynamic>? ??
            [];

        final result = dataList
            .map((e) => IcdModel.fromJson(e as Map<String, dynamic>))
            .toList();
        
        AppLogger.repository('ICD', 'search success', {'results': result.length});
        return result;
      },
      (error, stackTrace) {
        AppLogger.error('ICD.search failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, List<Icd>> getRegistrasiIcd(int registrasiId) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('ICD', 'getRegistrasiIcd', {'registrasiId': registrasiId});
        final response = await apiClient.get(
          ApiEndpoints.registrasiIcd(registrasiId),
        );

        final responseData = response.data as Map<String, dynamic>;
        final dataList =
            responseData['icd'] as List<dynamic>? ??
            responseData['data'] as List<dynamic>? ??
            [];

        final result = dataList
            .map((e) => IcdModel.fromJson(e as Map<String, dynamic>))
            .toList();
        
        AppLogger.repository('ICD', 'getRegistrasiIcd success', {'count': result.length});
        return result;
      },
      (error, stackTrace) {
        AppLogger.error('ICD.getRegistrasiIcd failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, Unit> addIcdToRegistrasi({
    required int registrasiId,
    required int icdId,
    required bool isPrimary,
    String? kasus,
  }) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('ICD', 'addToRegistrasi', {
          'registrasiId': registrasiId,
          'icdId': icdId,
          'isPrimary': isPrimary,
        });
        await apiClient.post(
          ApiEndpoints.registrasiIcd(registrasiId),
          data: {
            'icd_id': icdId,
            'is_primary': isPrimary ? 1 : 0,
            if (kasus != null) 'kasus': kasus,
          },
        );
        AppLogger.repository('ICD', 'addToRegistrasi success');
        return unit;
      },
      (error, stackTrace) {
        AppLogger.error('ICD.addToRegistrasi failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, Unit> removeIcdFromRegistrasi({
    required int registrasiId,
    required int icdId,
  }) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('ICD', 'removeFromRegistrasi', {
          'registrasiId': registrasiId,
          'icdId': icdId,
        });
        await apiClient.delete(
          ApiEndpoints.registrasiIcdDelete(registrasiId, icdId),
        );
        AppLogger.repository('ICD', 'removeFromRegistrasi success');
        return unit;
      },
      (error, stackTrace) {
        AppLogger.error('ICD.removeFromRegistrasi failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, Unit> updateRegistrasiIcd({
    required int registrasiId,
    required int icdId,
    required bool isPrimary,
    String? kasus,
  }) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('ICD', 'updateRegistrasiIcd', {
          'registrasiId': registrasiId,
          'icdId': icdId,
          'isPrimary': isPrimary,
        });
        await apiClient.put(
          ApiEndpoints.registrasiIcdUpdate(registrasiId, icdId),
          data: {
            'is_primary': isPrimary ? 1 : 0,
            if (kasus != null) 'kasus': kasus,
          },
        );
        AppLogger.repository('ICD', 'updateRegistrasiIcd success');
        return unit;
      },
      (error, stackTrace) {
        AppLogger.error('ICD.updateRegistrasiIcd failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }
}
