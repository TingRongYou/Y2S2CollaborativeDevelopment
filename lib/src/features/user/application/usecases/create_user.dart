// lib/src/features/user/application/usecases/create_user.dart

import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

/// Use case: Create a new user in the system.
///
/// According to Clean Architecture:
/// - The Presentation layer (UI/BLoC) prepares the proper User entity.
/// - This usecase simply forwards the request to the repository.
/// - The repository decides how to persist (Firestore, REST API, etc.).
///
/// This keeps the application layer independent of Firebase.
class CreateUser {
  final UserRepository _repository;

  CreateUser(this._repository);

  /// Executes the user creation.
  ///
  /// Optional: Add simple validation to prevent invalid data.
  Future<void> call(User user) {
    if (user.userId.isEmpty) {
      throw Exception("User ID cannot be empty");
    }
    if (user.email.isEmpty) {
      throw Exception("User email cannot be empty");
    }

    return _repository.createUser(user);
  }
}
