import '../entities/user.dart';

abstract class AuthRepository {
  // ----------------------------------------------------
  // SIGN IN
  // ----------------------------------------------------
  Future<User> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  // ----------------------------------------------------
  // SIGN UP (SINGLE USER MODEL)
  // ----------------------------------------------------
  Future<User> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String phone,
    required int age,
    required String password,
    required bool isTrustedUser,
  });

  // ----------------------------------------------------
  // PASSWORD RESET
  // ----------------------------------------------------
  Future<void> sendPasswordResetEmail(String email);

  // ----------------------------------------------------
  // CHANGE PASSWORD
  // ----------------------------------------------------
  Future<void> changePassword(String newPassword);

  // ----------------------------------------------------
  // SIGN OUT
  // ----------------------------------------------------
  Future<void> signOut();

  // ----------------------------------------------------
  // CURRENT USER
  // ----------------------------------------------------
  Future<User?> getCurrentUser();
}
