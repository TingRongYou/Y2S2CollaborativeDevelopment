import '../entities/user.dart';

abstract class UserRepository {
  Future<User> getUserById(String userId);

  Future<void> createUser(User user);

  Future<void> updateUser(User user);

  Future<void> deleteUser(String userId);

  /// 🔥 NEW: Get currently authenticated Firebase user
  Future<User?> getCurrentUser();
}
