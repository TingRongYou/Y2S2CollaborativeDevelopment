import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

//
// --------------------------- LOAD CURRENT USER ---------------------------
//

class AuthLoadCurrentUser extends AuthEvent {}

//
// --------------------------- SIGN IN ---------------------------
//

class AuthSignInRequested extends AuthEvent {
  final String email;
  final String password;

  AuthSignInRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

//
// --------------------------- SIGN UP ---------------------------
//

class AuthSignUpRequested extends AuthEvent {
  final String name;
  final String email;
  final String phone;
  final int age;
  final String password;

  AuthSignUpRequested({
    required this.name,
    required this.email,
    required this.phone,
    required this.age,
    required this.password,
  });

  @override
  List<Object?> get props => [name, email, phone, age, password];
}

//
// --------------------------- SIGN OUT ---------------------------
//

class AuthSignOutRequested extends AuthEvent {}

//
// ---------------------- PASSWORD RESET (FORGOT PASSWORD) ---------------------
//

class AuthPasswordResetRequested extends AuthEvent {
  final String email;

  AuthPasswordResetRequested(this.email);

  @override
  List<Object?> get props => [email];
}

//
// -------------------------- CHANGE PASSWORD --------------------------
//

class AuthChangePasswordRequested extends AuthEvent {
  final String newPassword;

  AuthChangePasswordRequested(this.newPassword);

  @override
  List<Object?> get props => [newPassword];
}
