import '../../domain/repositories/shared_access_repository.dart';

class GenerateInvitationCode {
  final SharedAccessRepository repository;

  GenerateInvitationCode(this.repository);

  /// Returns:
  /// { "code": String, "expiresAt": DateTime }
  Future<Map<String, dynamic>> call({required String elderlyUserId}) async {
    return await repository.createInvitationCode(elderlyUserId: elderlyUserId);
  }
}
