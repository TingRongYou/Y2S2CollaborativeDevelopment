import '../../domain/observer/alert_notifier.dart';
import '../../domain/services/alert_service.dart';
import '../../domain/repositories/shared_access_repository.dart';
import '../../domain/observer/trusted_user_observer_impl.dart';
import '../../domain/entities/alert.dart';

/// =======================================================
/// SharedAccessSetup
/// -------------------------------------------------------
/// Central wiring for Shared Access alert system
///
/// ✔ Observer Pattern
/// ✔ Firestore persistence
/// ✔ Real-time UI notification hook
/// =======================================================
class SharedAccessSetup {
  final AlertNotifier alertNotifier;
  final AlertService alertService;

  SharedAccessSetup._({
    required this.alertNotifier,
    required this.alertService,
  });

  /// 🔥 Factory constructor (REQUIRED)
  factory SharedAccessSetup({required SharedAccessRepository repository}) {
    final notifier = AlertNotifier();

    final service = AlertService(notifier: notifier, repository: repository);

    return SharedAccessSetup._(alertNotifier: notifier, alertService: service);
  }

  // =======================================================
  // 🔔 OBSERVER MANAGEMENT
  // =======================================================

  /// Attach trusted user observer
  /// `onAlert` → used by UI / Bloc to refresh alerts
  void attachTrustedUser({
    required String userId,
    required String name,
    void Function(Alert alert)? onAlert,
  }) {
    alertNotifier.attach(
      TrustedUserObserverImpl(userId: userId, name: name, onAlert: onAlert),
    );
  }

  /// Detach observer (unlink / logout)
  void detachTrustedUser(String userId) {
    alertNotifier.detachById(userId);
  }

  /// Clear all observers (logout cleanup)
  void clear() {
    alertNotifier.clear();
  }
}
