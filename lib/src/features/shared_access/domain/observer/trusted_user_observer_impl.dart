import 'package:flutter/foundation.dart'; // ✅ REQUIRED for debugPrint

import '../entities/alert.dart';
import 'trusted_user_observer.dart';

/// =======================================================
/// TrustedUserObserverImpl
/// -------------------------------------------------------
/// • Receives real-time alerts
/// • Filters alerts for this trusted user
/// • Triggers UI / Bloc updates
/// =======================================================
class TrustedUserObserverImpl implements TrustedUserObserver {
  @override
  final String userId;
  final String name;

  /// 🔔 Callback to notify UI / Bloc
  final void Function(Alert alert)? onAlert;

  TrustedUserObserverImpl({
    required this.userId,
    required this.name,
    this.onAlert,
  });

  @override
  void onAlertReceived(Alert alert) {
    // ✅ Only notify if this trusted user should receive it
    if (!alert.trustedUserIds.contains(userId)) return;

    // 🔔 Debug log (safe in Flutter)
    debugPrint("🔔 Alert for $name: ${alert.title}");

    // 🔥 Notify UI / Bloc
    onAlert?.call(alert);
  }
}
