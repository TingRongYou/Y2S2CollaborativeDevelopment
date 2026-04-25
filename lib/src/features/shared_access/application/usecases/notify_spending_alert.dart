import '../../domain/entities/alert.dart';
import '../../domain/repositories/shared_access_repository.dart';
import '../../domain/observer/alert_notifier.dart';

class NotifySpendingAlert {
  final SharedAccessRepository _repository;
  final AlertNotifier _notifier;

  NotifySpendingAlert({
    required SharedAccessRepository repository,
    required AlertNotifier notifier,
  }) : _repository = repository,
       _notifier = notifier;

  /// 💰 Spending limit exceeded
  /// Rule: ONE alert per elderly user per day
  /// Behavior: UPDATE amount if alert already exists
  Future<void> call({
    required String elderlyUserId,
    required double totalSpent,
  }) async {
    final trustedUserIds = await _repository.getTrustedUsers(elderlyUserId);
    if (trustedUserIds.isEmpty) return;

    final todayKey = DateTime.now().toIso8601String().substring(0, 10);
    final alertId = 'spending_limit_${elderlyUserId}_$todayKey';

    final alert = Alert(
      id: alertId,
      elderlyUserId: elderlyUserId,
      type: AlertType.spendingLimit,
      title: "Spending Limit Exceeded",
      message: "Transaction exceeded limit: RM $totalSpent",
      amount: totalSpent,
      createdAt: DateTime.now(),
      trustedUserIds: trustedUserIds,
      isRead: false,
    );

    // ✅ Always write using deterministic ID
    // This will CREATE once, then UPDATE amount
    await _repository.createAlert(alert);

    // 🔔 Notify observers so UI updates live
    _notifier.notifyObservers(alert);
  }
}
