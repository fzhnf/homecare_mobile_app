import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/anamnesa.dart';

abstract class AnamnesaRepository {
  TaskEither<Failure, Anamnesa?> getAnamnesa(int registrasiId);

  TaskEither<Failure, Anamnesa> createAnamnesa(int registrasiId, Anamnesa anamnesa);

  TaskEither<Failure, Anamnesa> updateAnamnesa(int id, Anamnesa anamnesa);

  TaskEither<Failure, Unit> deleteAnamnesa(int id);
}
