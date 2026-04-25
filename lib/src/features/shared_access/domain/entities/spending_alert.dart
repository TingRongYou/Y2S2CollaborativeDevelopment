import 'package:cloud_firestore/cloud_firestore.dart';

import 'alert.dart';

/// =======================================================
/// Domain entity representing a Spending Limit Alert
/// (Wrapper around base Alert for domain clarity)
/// =======================================================
class SpendingAlert {
  /// Base unified alert entity
  final Alert alert;

  /// Related transaction (optional business context)
  final String transactionId;

  const SpendingAlert({required this.alert, required this.transactionId});

  // =======================================================
  // Convenience getters (used by UI)
  // =======================================================
  String get id => alert.id;
  String get elderlyUserId => alert.elderlyUserId;
  String get title => alert.title;
  String get message => alert.message;
  DateTime get createdAt => alert.createdAt;
  bool get isRead => alert.isRead;
  double get amount => alert.amount;
  List<String> get trustedUserIds => alert.trustedUserIds;

  // =======================================================
  // Firestore → Domain
  // =======================================================
  factory SpendingAlert.fromFirestore(String docId, Map<String, dynamic> data) {
    return SpendingAlert(
      alert: Alert.fromFirestore(docId, data),
      transactionId: data['transactionId']?.toString() ?? '',
    );
  }

  // =======================================================
  // Domain → Firestore
  // =======================================================
  Map<String, dynamic> toFirestore() {
    return {
      "elderlyUserId": alert.elderlyUserId,
      "type": alert.type.toFirestore(), // spending_limit
      "title": alert.title,
      "message": alert.message,
      "amount": alert.amount,
      "createdAt": Timestamp.fromDate(alert.createdAt),
      "trustedUserIds": alert.trustedUserIds,
      "isRead": alert.isRead,
      "transactionId": transactionId,
    };
  }

  // =======================================================
  // Mark as read
  // =======================================================
  SpendingAlert markAsRead() {
    return SpendingAlert(
      alert: alert.copyWith(isRead: true),
      transactionId: transactionId,
    );
  }
}
