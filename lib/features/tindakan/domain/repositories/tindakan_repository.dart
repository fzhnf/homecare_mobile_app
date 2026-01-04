import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/tindakan.dart';

abstract class TindakanRepository {
  TaskEither<Failure, List<Tindakan>> searchTindakan(String query);

  TaskEither<Failure, List<Tindakan>> getRegistrasiTindakan(int registrasiId);

  TaskEither<Failure, Unit> addTindakanToRegistrasi({
    required int registrasiId,
    required int tindakanId,
    required int harga,
    required int jumlah,
    required int diskon,
    required bool isFree,
    String? petugasNama,
    String? keterangan,
  });

  TaskEither<Failure, Unit> removeTindakanFromRegistrasi({
    required int registrasiId,
    required int tindakanId,
  });

  TaskEither<Failure, Unit> updateRegistrasiTindakan({
    required int registrasiId,
    required int tindakanId,
    required int jumlah,
    required int diskon,
    required bool isFree,
    String? petugasNama,
    String? keterangan,
  });
}
