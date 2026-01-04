import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/anamnesa_model.dart';
import '../../domain/entities/anamnesa.dart';
import '../../domain/repositories/anamnesa_repository.dart';

class AnamnesaRepositoryImpl implements AnamnesaRepository {
  AnamnesaRepositoryImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  TaskEither<Failure, Anamnesa?> getAnamnesa(int registrasiId) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Anamnesa', 'get', {'registrasiId': registrasiId});
        final response = await apiClient.get(
          ApiEndpoints.registrasiAnamnesa(registrasiId),
        );
        final responseData = response.data as Map<String, dynamic>;
        
        final anamnesaData = responseData['anamnesa'] as Map<String, dynamic>?;
        if (anamnesaData == null || anamnesaData.isEmpty) {
          AppLogger.repository('Anamnesa', 'get - no data found');
          return null;
        }

        AppLogger.repository('Anamnesa', 'get success', {'id': anamnesaData['id']});
        return AnamnesaModel.fromJson(anamnesaData);
      },
      (error, stackTrace) {
        AppLogger.error('Anamnesa.get failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, Anamnesa> createAnamnesa(int registrasiId, Anamnesa anamnesa) {
    return TaskEither.tryCatch(
       () async {
        AppLogger.repository('Anamnesa', 'create', {'registrasiId': registrasiId});
        final anamnesaModel = anamnesa as AnamnesaModel;
        final response = await apiClient.post(
          ApiEndpoints.registrasiAnamnesa(registrasiId),
          data: anamnesaModel.toJson(),
        );

        final responseData = response.data as Map<String, dynamic>;
        final anamnesaData = responseData['anamnesa'] as Map<String, dynamic>?;
        
        if (anamnesaData == null) {
          throw Exception('Gagal membuat anamnesa: data kosong');
        }
        
        AppLogger.repository('Anamnesa', 'create success', {'id': anamnesaData['id']});
        return AnamnesaModel.fromJson(anamnesaData);
      },
      (error, stackTrace) {
        AppLogger.error('Anamnesa.create failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, Anamnesa> updateAnamnesa(int id, Anamnesa anamnesa) {
    return TaskEither.tryCatch(
       () async {
        AppLogger.repository('Anamnesa', 'update', {'id': id});
        final anamnesaModel = anamnesa as AnamnesaModel;
        final response = await apiClient.put(
          ApiEndpoints.anamnesaUpdate(id),
          data: anamnesaModel.toJson(),
        );

        final responseData = response.data as Map<String, dynamic>;
        final anamnesaData = responseData['anamnesa'] as Map<String, dynamic>?;
        
        if (anamnesaData == null) {
          throw Exception('Gagal memperbarui anamnesa: data kosong');
        }

        AppLogger.repository('Anamnesa', 'update success', {'id': id});
        return AnamnesaModel.fromJson(anamnesaData);
      },
      (error, stackTrace) {
        AppLogger.error('Anamnesa.update failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, Unit> deleteAnamnesa(int id) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Anamnesa', 'delete', {'id': id});
        await apiClient.delete(ApiEndpoints.anamnesaDelete(id));
        AppLogger.repository('Anamnesa', 'delete success', {'id': id});
        return unit;
      },
      (error, stackTrace) {
        AppLogger.error('Anamnesa.delete failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }
}
