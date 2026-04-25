import '../../domain/entities/user.dart';

/// Domain-level abstraction for all user-related operations.
///
/// The DATA layer must implement this using Firestore or any other backend.
abstract class UserRepository {
  /// Returns a User by its unique ID.
  /// Throws an exception if not found or backend error occurs.
  Future<User> getUserById(String userId);

  /// Creates a new user record in the data store.
  Future<void> createUser(User user);

  /// Updates an existing user record.
  Future<void> updateUser(User user);

  /// Deletes a user by ID.
  Future<void> deleteUser(String userId);
}
