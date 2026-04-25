import '../../domain/entities/alert.dart';
import '../../domain/repositories/shared_access_repository.dart';
import '../observer/alert_notifier.dart';
import '../observer/trusted_user_observer.dart';

/// AlertService
/// --------------------------------------------------
/// Responsibilities:
/// - Suspicious transaction alerts (always new)
/// - SOS / emergency alerts (always new)
///
/// ✅ Spending limit alerts are handled ONLY by NotifySpendingAlert
class AlertService {
  final AlertNotifier _notifier;
  final SharedAccessRepository _repository;

  AlertService({
    required AlertNotifier notifier,
    required SharedAccessRepository repository,
  }) : _notifier = notifier,
       _repository = repository;

  // ===================================================
  // 🚨 SUSPICIOUS TRANSACTION (ALWAYS NEW ALERT)
  // ===================================================
  Future<void> notifySuspiciousTransaction({
    required String elderlyUserId,
    required double amount,
    required String merchant,
  }) async {
    final trustedUserIds = await _repository.getTrustedUsers(elderlyUserId);
    if (trustedUserIds.isEmpty) return;

    final alert = Alert(
      id: _repository.generateAlertId(),
      elderlyUserId: elderlyUserId,
      type: AlertType.suspicious,
      title: "Suspicious Transaction",
      message: "RM $amount spent at $merchant",
      amount: amount,
      createdAt: DateTime.now(),
      trustedUserIds: trustedUserIds,
      isRead: false,
    );

    await _repository.createAlert(alert);

    // 🔔 Notify trusted users in real time
    _notifier.notifyObservers(alert);
  }

  // ===================================================
  // 🆘 EMERGENCY / SOS (ALWAYS NEW ALERT)
  // ===================================================
  Future<void> notifyEmergency({required String elderlyUserId}) async {
    final trustedUserIds = await _repository.getTrustedUsers(elderlyUserId);
    if (trustedUserIds.isEmpty) return;

    final alert = Alert(
      id: _repository.generateAlertId(),
      elderlyUserId: elderlyUserId,
      type: AlertType.sos,
      title: "Emergency Alert",
      message: "Emergency triggered by elderly user",
      amount: 0,
      createdAt: DateTime.now(),
      trustedUserIds: trustedUserIds,
      isRead: false,
    );

    await _repository.createAlert(alert);

    // 🔔 Notify trusted users in real time
    _notifier.notifyObservers(alert);
  }

  // ===================================================
  // 👀 OBSERVER MANAGEMENT
  // ===================================================
  void attachObserver(TrustedUserObserver observer) {
    _notifier.attach(observer);
  }

  void detachObserver(String userId) {
    _notifier.detachById(userId);
  }
}
