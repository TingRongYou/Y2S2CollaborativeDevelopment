// lib/src/features/user/application/usecases/change_password.dart

import '../../domain/repositories/auth_repository.dart';

/// Use case: Change the currently logged-in user's password.
///
/// This follows Clean Architecture:
/// - The UI calls this usecase.
/// - The usecase delegates the actual operation to the AuthRepository.
/// - The repository then calls FirebaseAuth internally.
///
/// Benefits:
/// - Your UI never touches Firebase directly.
/// - Easy to mock / test.
class ChangePassword {
  final AuthRepository _repository;

  ChangePassword(this._repository);

  /// Executes the password change request.
  ///
  /// Throws an exception if the repository or FirebaseAuth fails.
  Future<void> call(String newPassword) {
    if (newPassword.isEmpty) {
      throw Exception("New password cannot be empty");
    }

    if (newPassword.length < 6) {
      throw Exception("Password must be at least 6 characters long");
    }

    return _repository.changePassword(newPassword);
  }
}
