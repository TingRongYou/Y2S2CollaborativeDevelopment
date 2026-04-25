// lib/src/features/user/application/usecases/sign_in.dart

import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class SignIn {
  final AuthRepository _authRepository;

  SignIn(this._authRepository);

  /// Executes sign-in and returns the authenticated [User].
  ///
  /// Validates the inputs BEFORE calling Firebase.
  Future<User> call({required String email, required String password}) async {
    // ------------------------------
    // EMAIL VALIDATION
    // ------------------------------
    if (email.trim().isEmpty) {
      throw Exception("Email cannot be empty.");
    }

    final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");

    if (!emailRegex.hasMatch(email.trim())) {
      throw Exception("Invalid email format.");
    }

    // ------------------------------
    // PASSWORD VALIDATION
    // ------------------------------
    if (password.isEmpty) {
      throw Exception("Password cannot be empty.");
    }

    // ------------------------------
    // CALL REPOSITORY
    // ------------------------------
    try {
      return await _authRepository.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } catch (e) {
      // Firebase-specific error forwarding
      if (e.toString().contains("user-not-found")) {
        throw Exception("No account found with this email.");
      }
      if (e.toString().contains("wrong-password")) {
        throw Exception("Incorrect password. Please try again.");
      }

      throw Exception(e.toString());
    }
  }
}
