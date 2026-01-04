import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/icd.dart';

abstract class IcdRepository {
  TaskEither<Failure, List<Icd>> searchIcd(String query);

  TaskEither<Failure, List<Icd>> getRegistrasiIcd(int registrasiId);

  TaskEither<Failure, Unit> addIcdToRegistrasi({
    required int registrasiId,
    required int icdId,
    required bool isPrimary,
    String? kasus,
  });

  TaskEither<Failure, Unit> removeIcdFromRegistrasi({
    required int registrasiId,
    required int icdId,
  });

  TaskEither<Failure, Unit> updateRegistrasiIcd({
    required int registrasiId,
    required int icdId,
    required bool isPrimary,
    String? kasus,
  });
}
