// lib/src/features/user/application/usecases/get_current_user.dart

import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Use case: Retrieve the currently authenticated user.
///
/// Clean Architecture:
/// - Presentation (UI/BLoC) calls this use case.
/// - This use case calls the AuthRepository abstraction.
/// - The data layer (FirebaseAuthRepository) handles Firebase.
///
/// If no user is logged in, this returns `null`.
class GetCurrentUser {
  final AuthRepository _authRepository;

  GetCurrentUser(this._authRepository);

  /// Returns the currently authenticated User (ElderlyUser or TrustedUser)
  /// or `null` if not signed in.
  Future<User?> call() async {
    return await _authRepository.getCurrentUser();
  }
}
