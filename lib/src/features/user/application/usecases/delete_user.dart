// lib/src/features/user/application/usecases/delete_user.dart

import '../../domain/repositories/user_repository.dart';

/// Use case: Delete a user profile from the system.
///
/// Clean Architecture Principle:
/// - The UI/BLoC calls this use case.
/// - The use case delegates the task to the repository.
/// - The repository communicates with Firestore (or any data source).
///
/// This keeps the application layer independent from Firebase.
class DeleteUser {
  final UserRepository _repository;

  DeleteUser(this._repository);

  /// Executes the deletion of a user by ID.
  ///
  /// Optional: add validation for safety.
  Future<void> call(String userId) {
    if (userId.isEmpty) {
      throw Exception("Cannot delete user: userId is empty");
    }

    return _repository.deleteUser(userId);
  }
}
