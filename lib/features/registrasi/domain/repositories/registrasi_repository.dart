import 'dart:io';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/registrasi.dart';

abstract class RegistrasiRepository {
  TaskEither<Failure, ({List<Registrasi> items, int currentPage, int lastPage, int total})> getRegistrasiList({
    required int page,
    String? search,
    RegistrasiStatus? status,
    String? period,
  });


  TaskEither<Failure, Registrasi> getRegistrasiDetail(int id);

  TaskEither<Failure, ({Registrasi registrasi, int tagihanId})> generateTagihan(int id);

  /// Upload consent form file and return updated registrasi
  TaskEither<Failure, Registrasi> uploadConsent(int registrasiId, File file);
}
