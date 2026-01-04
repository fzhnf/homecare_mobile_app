import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  bool get isAuthenticated;

  TaskEither<Failure, User> login(String email, String password);

  TaskEither<Failure, Unit> logout();

  TaskEither<Failure, User> getUser();
}
