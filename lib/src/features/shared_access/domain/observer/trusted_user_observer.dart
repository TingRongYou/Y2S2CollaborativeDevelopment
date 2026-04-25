import '../entities/alert.dart';

/// Observer interface (Observer Pattern)
abstract class TrustedUserObserver {
  /// Unique user id (needed for detach)
  String get userId;

  /// Called when an alert is triggered
  void onAlertReceived(Alert alert);
}
