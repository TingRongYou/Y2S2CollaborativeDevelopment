import 'trusted_user_observer.dart';
import '../entities/alert.dart';

/// Subject in Observer Pattern
class AlertNotifier {
  final List<TrustedUserObserver> _observers = [];

  /// Attach observer (prevents duplicates)
  void attach(TrustedUserObserver observer) {
    final exists = _observers.any((o) => o.userId == observer.userId);
    if (!exists) {
      _observers.add(observer);
    }
  }

  /// Detach observer by trusted user ID
  void detachById(String userId) {
    _observers.removeWhere((o) => o.userId == userId);
  }

  /// Remove all observers (e.g. on logout)
  void clear() {
    _observers.clear();
  }

  /// Notify all observers safely
  void notifyObservers(Alert alert) {
    // Create snapshot to avoid concurrent modification
    final observersSnapshot = List<TrustedUserObserver>.from(_observers);

    for (final observer in observersSnapshot) {
      observer.onAlertReceived(alert);
    }
  }

  /// (Optional) Debug helper
  int get observerCount => _observers.length;
}
