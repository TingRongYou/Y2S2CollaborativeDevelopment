import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../application/usecases/sign_in.dart';
import '../../application/usecases/sign_up.dart';
import '../../application/usecases/send_password_reset.dart';
import '../../application/usecases/change_password.dart';
import '../../application/usecases/sign_out.dart';
import '../../application/usecases/get_current_user.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignIn _signIn;
  final SignUp _signUp;
  final SignOut _signOut;
  final SendPasswordReset _sendPasswordReset;
  final ChangePassword _changePassword;
  final GetCurrentUser _getCurrentUser;

  AuthBloc({required AuthRepository authRepository})
    : _signIn = SignIn(authRepository),
      _signUp = SignUp(authRepository),
      _signOut = SignOut(authRepository),
      _sendPasswordReset = SendPasswordReset(authRepository),
      _changePassword = ChangePassword(authRepository),
      _getCurrentUser = GetCurrentUser(authRepository),
      super(AuthInitial()) {
    on<AuthSignInRequested>(_onSignIn);
    on<AuthSignUpRequested>(_onSignUp);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthPasswordResetRequested>(_onPasswordReset);
    on<AuthChangePasswordRequested>(_onChangePassword);
    on<AuthLoadCurrentUser>(_onLoadCurrentUser);
  }

  // ----------------------------------------------------
  // SIGN IN
  // ----------------------------------------------------
  Future<void> _onSignIn(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      final user = await _signIn(email: event.email, password: event.password);
      emit(AuthSuccess(user));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ----------------------------------------------------
  // SIGN UP (NO ROLE)
  // ----------------------------------------------------
  Future<void> _onSignUp(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      await _signUp(
        name: event.name,
        email: event.email,
        phone: event.phone,
        age: event.age,
        password: event.password,
      );

      // After successful sign up, load current user
      final user = await _getCurrentUser();
      if (user != null) {
        emit(AuthSuccess(user));
      } else {
        emit(AuthLoggedOut());
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ----------------------------------------------------
  // PASSWORD RESET
  // ----------------------------------------------------
  Future<void> _onPasswordReset(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _sendPasswordReset(event.email);
      emit(AuthInitial());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ----------------------------------------------------
  // CHANGE PASSWORD
  // ----------------------------------------------------
  Future<void> _onChangePassword(
    AuthChangePasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _changePassword(event.newPassword);
      emit(AuthInitial());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // ----------------------------------------------------
  // SIGN OUT
  // ----------------------------------------------------
  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _signOut();
    emit(AuthLoggedOut());
  }

  // ----------------------------------------------------
  // LOAD CURRENT USER
  // ----------------------------------------------------
  Future<void> _onLoadCurrentUser(
    AuthLoadCurrentUser event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _getCurrentUser();
      if (user != null) {
        emit(AuthSuccess(user));
      } else {
        emit(AuthLoggedOut());
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
