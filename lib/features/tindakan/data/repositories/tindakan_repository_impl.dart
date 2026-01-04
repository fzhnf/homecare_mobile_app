import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/tindakan_model.dart';
import '../../domain/entities/tindakan.dart';
import '../../domain/repositories/tindakan_repository.dart';

class TindakanRepositoryImpl implements TindakanRepository {
  TindakanRepositoryImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  TaskEither<Failure, List<Tindakan>> searchTindakan(String query) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Tindakan', 'search', {'query': query});
        final response = await apiClient.get(
          '/tindakan',
          queryParameters: {'search': query, 'per_page': 20},
        );

        final responseData = response.data as Map<String, dynamic>;
        final dataList =
            responseData['data'] as List<dynamic>? ??
            responseData['tindakan'] as List<dynamic>? ??
            [];

        final result = dataList
            .map((e) => TindakanModel.fromJson(e as Map<String, dynamic>))
            .toList();
        
        AppLogger.repository('Tindakan', 'search success', {'results': result.length});
        return result;
      },
      (error, stackTrace) {
        AppLogger.error('Tindakan.search failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, List<Tindakan>> getRegistrasiTindakan(int registrasiId) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Tindakan', 'getRegistrasiTindakan', {'registrasiId': registrasiId});
        final response = await apiClient.get(
          ApiEndpoints.registrasiTindakan(registrasiId),
        );

        final responseData = response.data as Map<String, dynamic>;
        final dataList =
            responseData['tindakan'] as List<dynamic>? ??
            responseData['data'] as List<dynamic>? ??
            [];

        final result = dataList
            .map((e) => TindakanModel.fromJson(e as Map<String, dynamic>))
            .toList();
        
        AppLogger.repository('Tindakan', 'getRegistrasiTindakan success', {'count': result.length});
        return result;
      },
      (error, stackTrace) {
        AppLogger.error('Tindakan.getRegistrasiTindakan failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, Unit> addTindakanToRegistrasi({
    required int registrasiId,
    required int tindakanId,
    required int harga,
    required int jumlah,
    required int diskon,
    required bool isFree,
    String? petugasNama,
    String? keterangan,
  }) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Tindakan', 'addToRegistrasi', {
          'registrasiId': registrasiId,
          'tindakanId': tindakanId,
          'harga': harga,
          'jumlah': jumlah,
        });
        await apiClient.post(
          ApiEndpoints.registrasiTindakan(registrasiId),
          data: {
            'tindakan_id': tindakanId,
            'harga_satuan': harga,
            'jumlah': jumlah,
            'diskon': diskon,
            'is_free': isFree ? 1 : 0,
            if (petugasNama != null) 'petugas_nama': petugasNama,
            if (keterangan != null) 'keterangan': keterangan,
          },
        );
        AppLogger.repository('Tindakan', 'addToRegistrasi success');
        return unit;
      },
      (error, stackTrace) {
        AppLogger.error('Tindakan.addToRegistrasi failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, Unit> removeTindakanFromRegistrasi({
    required int registrasiId,
    required int tindakanId,
  }) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Tindakan', 'removeFromRegistrasi', {
          'registrasiId': registrasiId,
          'tindakanId': tindakanId,
        });
        await apiClient.delete(
          ApiEndpoints.registrasiTindakanDelete(registrasiId, tindakanId),
        );
        AppLogger.repository('Tindakan', 'removeFromRegistrasi success');
        return unit;
      },
      (error, stackTrace) {
        AppLogger.error('Tindakan.removeFromRegistrasi failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, Unit> updateRegistrasiTindakan({
    required int registrasiId,
    required int tindakanId,
    required int jumlah,
    required int diskon,
    required bool isFree,
    String? petugasNama,
    String? keterangan,
  }) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Tindakan', 'updateRegistrasiTindakan', {
          'registrasiId': registrasiId,
          'tindakanId': tindakanId,
          'jumlah': jumlah,
        });
        await apiClient.put(
          ApiEndpoints.registrasiTindakanUpdate(registrasiId, tindakanId),
          data: {
            'jumlah': jumlah,
            'diskon': diskon,
            'is_free': isFree ? 1 : 0,
            if (petugasNama != null) 'petugas_nama': petugasNama,
            if (keterangan != null) 'keterangan': keterangan,
          },
        );
        AppLogger.repository('Tindakan', 'updateRegistrasiTindakan success');
        return unit;
      },
      (error, stackTrace) {
        AppLogger.error('Tindakan.updateRegistrasiTindakan failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }
}
