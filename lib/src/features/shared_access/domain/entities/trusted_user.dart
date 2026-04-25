import '../entities/alert.dart';
import '../observer/trusted_user_observer.dart';

/// =======================================================
/// Concrete Observer (Observer Pattern)
/// Represents a trusted user linked to an elderly user
/// =======================================================
class TrustedUser implements TrustedUserObserver {
  @override
  final String userId;
  final String name;

  const TrustedUser({required this.userId, required this.name});

  /// =======================================================
  /// Called automatically when an alert is triggered
  /// =======================================================
  @override
  void onAlertReceived(Alert alert) {
    // 🔔 For now, log the alert
    // 🔮 Later: push notification / badge / real-time UI update
    print(
      "🔔 Alert for $name | "
      "Type: ${alert.type} | "
      "Title: ${alert.title} | "
      "Message: ${alert.message} | "
      "At: ${alert.createdAt}",
    );
  }
}
