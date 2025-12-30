import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/user_model.dart';
import 'auth_event_state.dart';

/// Authentication BLoC.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this.apiClient}) : super(const AuthInitial()) {
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
  }

  final ApiClient apiClient;

  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    if (!apiClient.isAuthenticated) {
      emit(const Unauthenticated());
      return;
    }

    try {
      final response = await apiClient.get('/user');
      final user = UserModel.fromJson(response.data as Map<String, dynamic>);
      emit(Authenticated(user: user));
    } catch (e) {
      // Token might be invalid
      await apiClient.clearToken();
      emit(const Unauthenticated());
    }
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());

    try {
      final response = await apiClient.post(
        '/login',
        data: {'email': event.email, 'password': event.password},
      );

      final data = response.data as Map<String, dynamic>;
      final token = data['token'] as String?;

      if (token != null) {
        await apiClient.saveToken(token);

        // Fetch user data
        final userResponse = await apiClient.get('/user');
        final user = UserModel.fromJson(
          userResponse.data as Map<String, dynamic>,
        );
        emit(Authenticated(user: user));
      } else {
        emit(const AuthError(message: 'Token tidak ditemukan'));
      }
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(AuthError(message: message));
    }
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());

    try {
      await apiClient.post('/logout');
    } catch (e) {
      // Ignore logout errors
    } finally {
      await apiClient.clearToken();
      emit(const Unauthenticated());
    }
  }
}
