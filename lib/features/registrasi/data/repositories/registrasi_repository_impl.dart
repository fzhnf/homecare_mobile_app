import 'dart:io';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_logger.dart';
import '../../data/models/registrasi_model.dart';
import '../../domain/entities/registrasi.dart';
import '../../domain/repositories/registrasi_repository.dart';

class RegistrasiRepositoryImpl implements RegistrasiRepository {
  RegistrasiRepositoryImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  TaskEither<Failure, ({List<Registrasi> items, int currentPage, int lastPage, int total})> getRegistrasiList({
    required int page,
    String? search,
    RegistrasiStatus? status,
    String? period,
  }) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Registrasi', 'getList', {
          'page': page,
          'search': search,
          'status': status?.value,
          'period': period,
        });

        final queryParams = <String, dynamic>{'page': page, 'per_page': 15};

        if (search != null && search.isNotEmpty) {
          queryParams['search'] = search;
        }

        if (status != null) {
          queryParams['status'] = status.value;
        }

        if (period != null && period.isNotEmpty) {
          queryParams['period'] = period;
        }

        final response = await apiClient.get(
          ApiEndpoints.registrasi,
          queryParameters: queryParams,
        );


        final responseData = response.data as Map<String, dynamic>;
        // The API nests pagination data under 'registrasi' key
        final data =
            responseData['registrasi'] as Map<String, dynamic>? ?? responseData;
        final items = (data['data'] as List<dynamic>? ?? [])
            .map((e) => RegistrasiModel.fromJson(e as Map<String, dynamic>))
            .toList();

        final currentPage = data['current_page'] as int? ?? 1;
        final lastPage = data['last_page'] as int? ?? 1;
        final total = data['total'] as int? ?? 0;

        AppLogger.repository('Registrasi', 'getList success', {
          'items': items.length,
          'currentPage': currentPage,
          'lastPage': lastPage,
          'total': total,
        });

        return (
          items: items,
          currentPage: currentPage,
          lastPage: lastPage,
          total: total,
        );
      },
      (error, stackTrace) {
        AppLogger.error('Registrasi.getList failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }


  @override
  TaskEither<Failure, Registrasi> getRegistrasiDetail(int id) {
    return TaskEither.tryCatch(
      () async {
        final response = await apiClient.get(ApiEndpoints.registrasiDetail(id));
        final responseData = response.data as Map<String, dynamic>;
        
        final registrasiData =
            responseData['registrasi'] as Map<String, dynamic>? ?? responseData;
        
        return RegistrasiModel.fromJson(registrasiData);
      },
      (error, stackTrace) {
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, ({Registrasi registrasi, int tagihanId})> generateTagihan(int id) {
    return TaskEither.tryCatch(
      () async {
        final response = await apiClient.get(
          ApiEndpoints.registrasiTagihanGenerate(id),
        );

        final responseData = response.data as Map<String, dynamic>;
        
        // Extract tagihanId from root or nested 'data' key
        final tagihanId = responseData['tagihan_id'] as int? ?? 
                         responseData['id'] as int? ??
                         (responseData['data'] as Map<String, dynamic>?)?['id'] as int?;

        if (tagihanId == null) {
            throw Exception("Failed to generate tagihan: tagihanId is null");
        }

        // Fetch updated detail
        final detailResponse = await apiClient.get(
          ApiEndpoints.registrasiDetail(id),
        );
        final detailData = detailResponse.data as Map<String, dynamic>;
        final registrasiData =
            detailData['registrasi'] as Map<String, dynamic>? ?? detailData;
        final registrasi = RegistrasiModel.fromJson(registrasiData);

        return (registrasi: registrasi, tagihanId: tagihanId);
      },
      (error, stackTrace) {
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, Registrasi> uploadConsent(int registrasiId, File file) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Registrasi', 'uploadConsent', {
          'registrasiId': registrasiId,
          'fileName': file.path.split('/').last,
        });

        // Upload file
        await apiClient.uploadFile(
          ApiEndpoints.registrasiUploadConsent(registrasiId),
          file: file,
          fieldName: 'file_persetujuan',
        );

        // Fetch and return updated registrasi
        final response = await apiClient.get(
          ApiEndpoints.registrasiDetail(registrasiId),
        );
        final responseData = response.data as Map<String, dynamic>;
        final registrasiData =
            responseData['registrasi'] as Map<String, dynamic>? ?? responseData;

        AppLogger.repository('Registrasi', 'uploadConsent success', {
          'registrasiId': registrasiId,
        });

        return RegistrasiModel.fromJson(registrasiData);
      },
      (error, stackTrace) {
        AppLogger.error('Registrasi.uploadConsent failed', error, stackTrace);
        return ServerFailure(
          message: error.toString().replaceAll('Exception: ', ''),
        );
      },
    );
  }
}
