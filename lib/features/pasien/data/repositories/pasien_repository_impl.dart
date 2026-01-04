import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/pasien_model.dart';
import '../../domain/entities/pasien.dart';
import '../../domain/entities/ai_analysis.dart';
import '../models/ai_analysis_model.dart';
import '../../domain/repositories/pasien_repository.dart';

class PasienRepositoryImpl implements PasienRepository {
  PasienRepositoryImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  TaskEither<Failure, PasienListResult> getPasienList({
    required int page,
    String? search,
    String? gender,
    String? period,
  }) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Pasien', 'getList', {
          'page': page,
          'search': search,
          'gender': gender,
          'period': period,
        });

        final queryParams = <String, dynamic>{'page': page, 'per_page': 15};

        if (search != null && search.isNotEmpty) {
          queryParams['search'] = search;
        }

        if (gender != null && gender.isNotEmpty) {
          queryParams['gender'] = gender;
        }

        if (period != null && period.isNotEmpty) {
          queryParams['period'] = period;
        }

        final response = await apiClient.get(
          ApiEndpoints.pasien,
          queryParameters: queryParams,
        );

        final responseData = response.data as Map<String, dynamic>;
        final data =
            responseData['pasien'] as Map<String, dynamic>? ?? responseData;
        final items = (data['data'] as List<dynamic>? ?? [])
            .map((e) => PasienModel.fromJson(e as Map<String, dynamic>))
            .toList();

        final currentPage = data['current_page'] as int? ?? 1;
        final lastPage = data['last_page'] as int? ?? 1;
        final total = data['total'] as int? ?? 0;

        AppLogger.repository('Pasien', 'getList success', {
          'items': items.length,
          'currentPage': currentPage,
          'lastPage': lastPage,
          'total': total,
        });

        return PasienListResult(
          pasienList: items,
          currentPage: currentPage,
          lastPage: lastPage,
          total: total,
        );
      },
      (error, stackTrace) {
        AppLogger.error('Pasien.getList failed', error, stackTrace);
        return ServerFailure(
          message: error.toString().replaceAll('Exception: ', ''),
        );
      },
    );
  }

  @override
  TaskEither<Failure, Pasien> getPasienDetail(int id) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Pasien', 'getDetail', {'id': id});
        final response = await apiClient.get(ApiEndpoints.pasienDetail(id));
        final responseData = response.data as Map<String, dynamic>;
        final pasienData =
            responseData['pasien'] as Map<String, dynamic>? ?? responseData;
        AppLogger.repository('Pasien', 'getDetail success', {'id': id});
        return PasienModel.fromJson(pasienData);
      },
      (error, stackTrace) {
        AppLogger.error('Pasien.getDetail failed', error, stackTrace);
        return ServerFailure(
          message: error.toString().replaceAll('Exception: ', ''),
        );
      },
    );
  }

  @override
  TaskEither<Failure, Unit> createPasien(Pasien pasien) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Pasien', 'create', {'nama': pasien.nama});
        final pasienModel = pasien as PasienModel;
        await apiClient.post(
          ApiEndpoints.pasienStore,
          data: pasienModel.toJson(),
        );
        AppLogger.repository('Pasien', 'create success');
        return unit;
      },
      (error, stackTrace) {
        AppLogger.error('Pasien.create failed', error, stackTrace);
        return ServerFailure(
          message: error.toString().replaceAll('Exception: ', ''),
        );
      },
    );
  }

  @override
  TaskEither<Failure, Unit> updatePasien(int id, Pasien pasien) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Pasien', 'update', {
          'id': id,
          'nama': pasien.nama,
        });
        final pasienModel = pasien as PasienModel;
        await apiClient.put(
          ApiEndpoints.pasienUpdate(id),
          data: pasienModel.toJson(),
        );
        AppLogger.repository('Pasien', 'update success', {'id': id});
        return unit;
      },
      (error, stackTrace) {
        AppLogger.error('Pasien.update failed', error, stackTrace);
        return ServerFailure(
          message: error.toString().replaceAll('Exception: ', ''),
        );
      },
    );
  }

  @override
  TaskEither<Failure, Unit> deletePasien(int id) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Pasien', 'delete', {'id': id});
        await apiClient.delete(ApiEndpoints.pasienDelete(id));
        AppLogger.repository('Pasien', 'delete success', {'id': id});
        return unit;
      },
      (error, stackTrace) {
        AppLogger.error('Pasien.delete failed', error, stackTrace);
        return ServerFailure(
          message: error.toString().replaceAll('Exception: ', ''),
        );
      },
    );
  }

  @override
  TaskEither<Failure, AiAnalysis> getAiAnalysis(
    int pasienId,
    int registrationsCount,
  ) {
    return TaskEither.fromTask(
      Task(() async {
        await Future.delayed(const Duration(seconds: 2)); // Simulate network

        // Mock Data matching web structure
        final mockAnalysis = AiAnalysisModel(
          id: 123,
          modelDigunakan: 'gpt-4o-mini',
          createdAt: DateTime.now(),
          waktuResponsMs: 1250,
          totalTokens: 850,
          hasil: AnalysisDataModel(
            riskLevel: 'MODERATE',
            riskScore: 65,
            keyFindings: const [
              AnalysisFindingModel(
                category: 'medis',
                severity: 'high',
                finding:
                    'Peningkatan frekuensi kunjungan dengan keluhan serupa',
                dataSource: 'Riwayat Kunjungan',
                confidenceLevel: 'high',
              ),
              AnalysisFindingModel(
                category: 'administrasi',
                severity: 'low',
                finding: 'Status pembayaran lancar',
                dataSource: 'Riwayat Tagihan',
                confidenceLevel: 'high',
              ),
            ],
            recommendations: const [
              AnalysisRecommendationModel(
                priority: 'high',
                action: 'Jadwalkan pemeriksaan spesialis',
                rationale:
                    'Gejala menetap meski sudah diberikan terapi standar',
                dataBasis: 'berdasarkan_indikasi',
              ),
              AnalysisRecommendationModel(
                priority: 'medium',
                action: 'Evaluasi pola makan',
                rationale: 'Riwayat keluhan lambung berulang',
                dataBasis: 'preventif',
              ),
            ],
          ),
        );

        return mockAnalysis.toEntity();
      }),
    );
  }
}
