import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/tagihan.dart';

abstract class TagihanRepository {
  TaskEither<Failure, ({List<Tagihan> items, int currentPage, int lastPage})> getTagihanList({
    required int page,
    String? search,
    StatusPembayaran? status,
  });

  TaskEither<Failure, Tagihan> getTagihanDetail(int id);

  TaskEither<Failure, Tagihan> markAsPaid(int id, String dicetakOleh);

  TaskEither<Failure, String> downloadPdf(int id);
}
