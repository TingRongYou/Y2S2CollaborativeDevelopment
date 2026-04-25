import '../../domain/entities/user.dart';

/// Domain interface for Authentication operations.
abstract class AuthRepository {
  /// Signs in a user with email and password.
  Future<User> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Registers a new user (single User model).
  Future<User> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String phone,
    required int age,
    required String password,
    required String financeAccountId,
    required bool isTrustedUser,
  });

  /// Signs out the current user.
  Future<void> signOut();

  /// Sends a password reset email.
  Future<void> sendPasswordResetEmail(String email);

  /// Changes the password for the currently logged-in user.
  Future<void> changePassword(String newPassword);

  /// Retrieves the currently logged-in user, or null if none.
  Future<User?> getCurrentUser();
}
