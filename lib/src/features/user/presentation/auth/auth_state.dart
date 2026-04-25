import '../../domain/entities/user.dart';

/// Authentication States
abstract class AuthState {}

/// Initial idle state
class AuthInitial extends AuthState {}

/// During sign in / sign up / password change
class AuthLoading extends AuthState {}

/// When sign in or sign up succeeds
class AuthSuccess extends AuthState {
  final User user;

  AuthSuccess(this.user);
}

/// When logout succeeds
class AuthLoggedOut extends AuthState {}

/// When any auth-related operation fails
class AuthError extends AuthState {
  final String message;

  AuthError(this.message);
}
