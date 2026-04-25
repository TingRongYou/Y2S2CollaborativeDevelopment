// lib/src/features/user/application/usecases/send_password_reset.dart

import '../../domain/repositories/auth_repository.dart';

/// Use case: Send a password reset email to a user.
///
/// Clean Architecture:
/// - The UI/BLoC calls this use case.
/// - It delegates to the AuthRepository.
/// - The data layer (FirebaseAuthRepository) actually sends the email.
///
/// This keeps the application layer independent from Firebase.
class SendPasswordReset {
  final AuthRepository _authRepository;

  SendPasswordReset(this._authRepository);

  /// Sends a password reset email to the given address.
  ///
  /// Validates the email before sending.
  Future<void> call(String email) async {
    if (email.isEmpty) {
      throw Exception("Email cannot be empty.");
    }

    // Forward request to repository implementation (FirebaseAuth)
    await _authRepository.sendPasswordResetEmail(email);
  }
}
