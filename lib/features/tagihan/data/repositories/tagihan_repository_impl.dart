import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_logger.dart';
import 'package:path_provider/path_provider.dart';
import '../../data/models/tagihan_model.dart';
import '../../domain/entities/tagihan.dart';
import '../../domain/repositories/tagihan_repository.dart';

class TagihanRepositoryImpl implements TagihanRepository {
  TagihanRepositoryImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  TaskEither<Failure, ({List<Tagihan> items, int currentPage, int lastPage})> getTagihanList({
    required int page,
    String? search,
    StatusPembayaran? status,
  }) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Tagihan', 'getList', {
          'page': page,
          'search': search,
          'status': status?.value,
        });

        final queryParams = <String, dynamic>{'page': page, 'per_page': 15};

        if (search != null && search.isNotEmpty) {
          queryParams['search'] = search;
        }

        if (status != null) {
          queryParams['status_pembayaran'] = status.value;
        }

        final response = await apiClient.get(
          ApiEndpoints.tagihan,
          queryParameters: queryParams,
        );

        final responseData = response.data as Map<String, dynamic>;
        final data =
            responseData['tagihan'] as Map<String, dynamic>? ?? responseData;
        final items = (data['data'] as List<dynamic>? ?? [])
            .map((e) => TagihanModel.fromJson(e as Map<String, dynamic>))
            .toList();

        final currentPage = data['current_page'] as int? ?? 1;
        final lastPage = data['last_page'] as int? ?? 1;

        AppLogger.repository('Tagihan', 'getList success', {
          'items': items.length,
          'currentPage': currentPage,
          'lastPage': lastPage,
        });

        return (
          items: items,
          currentPage: currentPage,
          lastPage: lastPage,
        );
      },
      (error, stackTrace) {
        AppLogger.error('Tagihan.getList failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, Tagihan> getTagihanDetail(int id) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Tagihan', 'getDetail', {'id': id});
        final response = await apiClient.get(ApiEndpoints.tagihanDetail(id));
        final responseData = response.data as Map<String, dynamic>;
        
        final tagihanData =
            responseData['tagihan'] as Map<String, dynamic>? ?? responseData;
        
        AppLogger.repository('Tagihan', 'getDetail success', {'id': id});
        return TagihanModel.fromJson(tagihanData);
      },
      (error, stackTrace) {
        AppLogger.error('Tagihan.getDetail failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, Tagihan> markAsPaid(int id, String dicetakOleh) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Tagihan', 'markAsPaid', {'id': id, 'dicetakOleh': dicetakOleh});
        await apiClient.put(
          ApiEndpoints.tagihanUpdate(id),
          data: {
            'status_pembayaran': 'sudah_dibayar',
            'dicetak_oleh': dicetakOleh,
          },
        );

        final response = await apiClient.get(ApiEndpoints.tagihanDetail(id));
        final responseData = response.data as Map<String, dynamic>;
        final tagihanData =
            responseData['tagihan'] as Map<String, dynamic>? ?? responseData;
        
        AppLogger.repository('Tagihan', 'markAsPaid success', {'id': id});
        return TagihanModel.fromJson(tagihanData);
      },
      (error, stackTrace) {
        AppLogger.error('Tagihan.markAsPaid failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, String> downloadPdf(int id) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Tagihan', 'downloadPdf', {'id': id});
        
        final tempDir = await getTemporaryDirectory();
        final savePath = '${tempDir.path}/tagihan_$id.pdf';
        
        await apiClient.downloadFile(
           ApiEndpoints.tagihanDownloadPdf(id),
           savePath,
        );
        AppLogger.repository('Tagihan', 'downloadPdf success', {'savePath': savePath});
        return savePath;
      },
      (error, stackTrace) {
        AppLogger.error('Tagihan.downloadPdf failed', error, stackTrace);
        return ServerFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }
}
