import 'package:equatable/equatable.dart';
import '../../domain/entities/user.dart';

/// Authentication events.
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Check current authentication status.
class CheckAuthStatusEvent extends AuthEvent {
  const CheckAuthStatusEvent();
}

/// Login with email and password.
class LoginEvent extends AuthEvent {
  const LoginEvent({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

/// Logout current user.
class LogoutEvent extends AuthEvent {
  const LogoutEvent();
}

/// Authentication states.
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state before auth check.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Loading state during auth operations.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Authenticated state with user data.
class Authenticated extends AuthState {
  const Authenticated({required this.user});

  final User user;

  @override
  List<Object?> get props => [user];
}

/// Unauthenticated state.
class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// Authentication error state.
class AuthError extends AuthState {
  const AuthError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
