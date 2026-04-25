// lib/src/features/user/application/usecases/update_user.dart

import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';

/// Use case: Update an existing user's profile information.
///
/// Clean Architecture:
/// - UI collects input only
/// - BLoC calls this use case
/// - This use case performs ALL validation
/// - Repository handles persistence only
class UpdateUser {
  final UserRepository _repository;

  UpdateUser(this._repository);

  /// Executes the update operation.
  ///
  /// Throws [Exception] if validation fails.
  Future<void> call(User user) async {
    // =========================
    // BASIC SAFETY CHECKS
    // =========================
    if (user.userId.isEmpty) {
      throw Exception("Cannot update profile: user ID is missing.");
    }

    // =========================
    // NAME VALIDATION
    // Alphabet + spaces only
    // =========================
    if (user.name.trim().isEmpty) {
      throw Exception("Name cannot be empty.");
    }

    final nameRegex = RegExp(r'^[A-Za-z ]+$');
    if (!nameRegex.hasMatch(user.name.trim())) {
      throw Exception("Name can only contain letters and spaces.");
    }

    // =========================
    // EMAIL VALIDATION (STRICT)
    // Rejects @gmail.co
    // =========================
    if (user.email.trim().isEmpty) {
      throw Exception("Email cannot be empty.");
    }

    final emailRegex = RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{3,}$',
    );

    if (!emailRegex.hasMatch(user.email.trim())) {
      throw Exception("Enter a valid email address.");
    }

    // =========================
    // PHONE VALIDATION (MY)
    // =========================
    if (user.phone.trim().isEmpty) {
      throw Exception("Phone number cannot be empty.");
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(user.phone)) {
      throw Exception("Phone number must contain digits only.");
    }

    if (!user.phone.startsWith('01')) {
      throw Exception("Phone number must start with 01.");
    }

    if (user.phone.length < 10 || user.phone.length > 11) {
      throw Exception("Phone number must be 10–11 digits.");
    }

    if (RegExp(r'^0+$').hasMatch(user.phone)) {
      throw Exception("Phone number cannot be all zeros.");
    }

    // =========================
    // AGE VALIDATION
    // =========================
    if (user.age < 10 || user.age > 120) {
      throw Exception("Age must be between 10 and 120.");
    }

    // =========================
    // PERSIST UPDATE
    // =========================
    await _repository.updateUser(user);
  }
}
