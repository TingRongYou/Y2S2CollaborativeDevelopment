// lib/src/features/user/application/usecases/get_user_profile.dart

import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

/// Use case: Retrieve a user's profile information using their userId.
///
/// Clean Architecture:
/// - The UI or BLoC calls this use case.
/// - The use case delegates the logic to the UserRepository.
/// - The repository decides how to load the profile (Firestore, REST API, local storage, etc.).
///
/// If the repository implementation cannot find the user:
/// - It may throw an error OR return null, depending on design.
///   (Current design: repository throws.)
class GetUserProfile {
  final UserRepository _repository;

  GetUserProfile(this._repository);

  /// Executes the use case to fetch a user profile.
  ///
  /// Optional validation added for safety.
  Future<User> call(String userId) {
    if (userId.isEmpty) {
      throw Exception("Cannot load profile: userId is empty");
    }

    return _repository.getUserById(userId);
  }
}
