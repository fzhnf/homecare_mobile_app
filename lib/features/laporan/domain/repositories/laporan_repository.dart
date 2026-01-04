import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../tagihan/domain/entities/tagihan.dart';
import '../entities/schedule_data.dart';

abstract class LaporanRepository {
  TaskEither<Failure, ScheduleData> getSchedule({
    String? search,
    String? status,
  });

  TaskEither<Failure, List<Tagihan>> getReport({
    String? search,
  });
}

