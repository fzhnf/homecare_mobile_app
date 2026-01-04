import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/pasien.dart';
import '../entities/ai_analysis.dart';

class PasienListResult {
  final List<Pasien> pasienList;
  final int currentPage;
  final int lastPage;
  final int total;

  PasienListResult({
    required this.pasienList,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });
}

abstract class PasienRepository {
  TaskEither<Failure, PasienListResult> getPasienList({
    required int page,
    String? search,
    String? gender,
    String? period,
  });

  TaskEither<Failure, Pasien> getPasienDetail(int id);

  TaskEither<Failure, Unit> createPasien(Pasien pasien);

  TaskEither<Failure, Unit> updatePasien(int id, Pasien pasien);

  TaskEither<Failure, Unit> deletePasien(int id);

  TaskEither<Failure, AiAnalysis> getAiAnalysis(
    int pasienId,
    int registrationsCount,
  );
}
