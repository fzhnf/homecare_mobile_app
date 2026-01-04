import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/user_model.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  bool get isAuthenticated => apiClient.isAuthenticated;

  @override
  TaskEither<Failure, User> login(String email, String password) {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Auth', 'login', {'email': email});
        final response = await apiClient.post(
          '/login',
          data: {'email': email, 'password': password},
        );

        final data = response.data as Map<String, dynamic>;
        final token = data['token'] as String?;

        if (token != null) {
          await apiClient.saveToken(token);

          final userResponse = await apiClient.get('/user');
          final user = UserModel.fromJson(
            userResponse.data as Map<String, dynamic>,
          );
          AppLogger.repository('Auth', 'login success', {'userId': user.id, 'name': user.name});
          return user;
        } else {
          throw Exception('Token tidak ditemukan');
        }
      },
      (error, stackTrace) {
        AppLogger.error('Auth.login failed', error, stackTrace);
        return AuthFailure(message: error.toString().replaceAll('Exception: ', ''));
      },
    );
  }

  @override
  TaskEither<Failure, Unit> logout() {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Auth', 'logout');
        try {
          await apiClient.post('/logout');
        } catch (_) {
          // Ignore logout errors
        } finally {
          await apiClient.clearToken();
        }
        AppLogger.repository('Auth', 'logout success');
        return unit;
      },
      (error, stackTrace) {
        AppLogger.error('Auth.logout failed', error, stackTrace);
        return const AuthFailure();
      },
    );
  }

  @override
  TaskEither<Failure, User> getUser() {
    return TaskEither.tryCatch(
      () async {
        AppLogger.repository('Auth', 'getUser');
        final response = await apiClient.get('/user');
        final user = UserModel.fromJson(response.data as Map<String, dynamic>);
        AppLogger.repository('Auth', 'getUser success', {'userId': user.id});
        return user;
      },
      (error, stackTrace) {
        AppLogger.error('Auth.getUser failed', error, stackTrace);
        apiClient.clearToken();
        return const AuthFailure();
      },
    );
  }
}
