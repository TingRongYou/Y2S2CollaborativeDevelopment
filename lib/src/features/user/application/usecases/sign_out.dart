// lib/src/features/user/application/usecases/sign_out.dart

import '../../domain/repositories/auth_repository.dart';

/// Use case: Sign out the currently authenticated user.
///
/// Clean Architecture:
/// - UI/BLoC calls this use case.
/// - This use case delegates the action to the AuthRepository.
/// - The repository implementation (FirebaseAuthRepository)
///   performs the actual Firebase sign-out.
///
/// The application layer remains independent from Firebase.
class SignOut {
  final AuthRepository _authRepository;

  SignOut(this._authRepository);

  /// Executes the sign-out operation.
  Future<void> call() async {
    await _authRepository.signOut();
  }
}
