import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event_state.dart';

/// Authentication BLoC.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this.repository}) : super(const AuthInitial()) {
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
  }

  final AuthRepository repository;

  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    if (!repository.isAuthenticated) {
      emit(const Unauthenticated());
      return;
    }

    final result = await repository.getUser().run();

    result.fold(
      (failure) {
        // Token might be invalid
        emit(const Unauthenticated());
      },
      (user) {
        emit(Authenticated(user: user));
      },
    );
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());

    final result = await repository.login(event.email, event.password).run();

    result.fold(
      (failure) {
        emit(AuthError(message: failure.message ?? 'Login gagal'));
      },
      (user) {
        emit(Authenticated(user: user));
      },
    );
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());

    await repository.logout().run();
    emit(const Unauthenticated());
  }
}
