// lib/src/features/user/application/usecases/sign_up.dart

import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class SignUp {
  final AuthRepository _authRepository;

  SignUp(this._authRepository);

  Future<User> call({
    required String name,
    required String email,
    required String phone,
    required int age,
    required String password,
  }) async {
    // ============================================================
    //  VALIDATION SECTION
    // ============================================================

    if (name.trim().isEmpty) {
      throw Exception("Name cannot be empty.");
    }

    final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
    if (email.isEmpty) {
      throw Exception("Email cannot be empty.");
    }
    if (!emailRegex.hasMatch(email)) {
      throw Exception("Invalid email format.");
    }

    final phoneRegex = RegExp(r"^[0-9]+$");
    if (phone.isEmpty) {
      throw Exception("Phone number cannot be empty.");
    }
    if (!phoneRegex.hasMatch(phone)) {
      throw Exception("Phone number must contain digits only.");
    }
    if (phone.length < 10 || phone.length > 11) {
      throw Exception("Phone number must be between 10 and 11 digits.");
    }

    if (age < 10 || age > 120) {
      throw Exception("Age must be between 10 and 120.");
    }

    if (password.isEmpty) {
      throw Exception("Password cannot be empty.");
    }
    if (password.length < 8) {
      throw Exception("Password must be at least 8 characters long.");
    }

    final passwordRegex = RegExp(r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d).+$');
    if (!passwordRegex.hasMatch(password)) {
      throw Exception(
        "Password must include uppercase, lowercase, and a number.",
      );
    }

    // ============================================================
    //  FIREBASE AUTH + USER CREATION
    // ============================================================
    try {
      return await _authRepository.signUpWithEmailAndPassword(
        name: name,
        email: email,
        phone: phone,
        age: age,
        password: password,

        // 🔑 Role
        isTrustedUser: false,
      );
    } catch (e) {
      if (e.toString().contains("email-already-in-use")) {
        throw Exception("This email is already registered.");
      }
      throw Exception(e.toString());
    }
  }
}
