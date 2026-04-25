import '../entities/alert.dart';

/// =======================================================
/// Shared Access Repository (Domain Contract)
/// =======================================================
abstract class SharedAccessRepository {
  // =============================
  // ALERT ID
  // =============================
  String generateAlertId();

  // =============================
  // INVITATION CODES
  // =============================
  Future<Map<String, dynamic>> createInvitationCode({
    required String elderlyUserId,
  });

  Future<Map<String, dynamic>?> getActiveInvitationCode(String elderlyUserId);

  Future<String> validateAndConsumeInvitationCode(String code);

  // =============================
  // TRUSTED ACCESS
  // =============================
  Future<void> linkTrustedUser({
    required String elderlyUserId,
    required String trustedUserId,
  });

  Future<List<String>> getLinkedElderlyUsers(String trustedUserId);

  Future<List<String>> getTrustedUsers(String elderlyUserId);

  Future<void> removeTrustedUser({
    required String elderlyUserId,
    required String trustedUserId,
  });

  // =============================
  // 🔔 ALERTS
  // =============================
  Future<void> createAlert(Alert alert);

  /// 🔥 REQUIRED — prevents duplicate alerts
  Future<bool> alertExists(String alertId);

  /// ⚠️ Existing (general-purpose, keep for compatibility)
  Future<int> countAlerts({
    required String elderlyUserId,
    required DateTime since,
  });

  /// ✅ Spending-limit rule (daily)
  Future<int> countSpendingLimitAlertsForToday({
    required String elderlyUserId,
    required DateTime since,
  });

  Future<List<Alert>> getAlertsForTrustedUser({required String trustedUserId});

  // =============================
  // USER INFO
  // =============================
  Future<String> getElderlyName(String elderlyUserId);

  Future<Map<String, dynamic>> getUserData(String userId);
}
