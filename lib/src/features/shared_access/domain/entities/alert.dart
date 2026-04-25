import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// =======================================================
/// Domain entity representing an alert
/// Sent from Elderly User → Trusted Users
/// =======================================================
class Alert extends Equatable {
  /// Firestore document ID
  final String id;

  /// Elderly (owner) who triggered the alert
  final String elderlyUserId;

  /// Alert type
  final AlertType type;

  /// Short title shown in alert list
  final String title;

  /// Full message shown to trusted users
  final String message;

  /// Optional amount involved (0 for SOS)
  final double amount;

  /// When the alert was created (LOCAL TIME)
  final DateTime createdAt;

  /// Which trusted users can see this alert
  final List<String> trustedUserIds;

  /// Whether THIS trusted user has read it
  final bool isRead;

  const Alert({
    required this.id,
    required this.elderlyUserId,
    required this.type,
    required this.title,
    required this.message,
    required this.amount,
    required this.createdAt,
    required this.trustedUserIds,
    required this.isRead,
  });

  // 🔥 IMPORTANT: include createdAt so UI updates correctly
  @override
  List<Object?> get props => [
    id,
    elderlyUserId,
    type,
    title,
    message,
    amount,
    createdAt,
    isRead,
  ];

  // =======================================================
  // Firestore → Domain (SAFE + LOCAL TIME)
  // =======================================================
  factory Alert.fromFirestore(String docId, Map<String, dynamic> data) {
    final Timestamp? ts = data['createdAt'] as Timestamp?;

    return Alert(
      id: docId,
      elderlyUserId: data['elderlyUserId'] as String,
      type: AlertTypeX.fromString(data['type'] as String),
      title: data['title'] as String,
      message: data['message'] as String,
      amount: (data['amount'] ?? 0).toDouble(),

      // ✅ FIX: handle serverTimestamp + convert to local time
      createdAt: (ts?.toDate() ?? DateTime.now()).toLocal(),

      trustedUserIds: List<String>.from(data['trustedUserIds'] ?? const []),
      isRead: data['isRead'] ?? false,
    );
  }

  // =======================================================
  // Copy helper (mark-as-read, etc.)
  // =======================================================
  Alert copyWith({bool? isRead}) {
    return Alert(
      id: id,
      elderlyUserId: elderlyUserId,
      type: type,
      title: title,
      message: message,
      amount: amount,
      createdAt: createdAt,
      trustedUserIds: trustedUserIds,
      isRead: isRead ?? this.isRead,
    );
  }
}

/// =======================================================
/// Alert Types
/// =======================================================
enum AlertType { sos, suspicious, spendingLimit, warning, alert, info }

/// =======================================================
/// AlertType helpers (Firestore mapping)
/// =======================================================
extension AlertTypeX on AlertType {
  static AlertType fromString(String raw) {
    switch (raw) {
      case 'sos':
        return AlertType.sos;
      case 'suspicious':
        return AlertType.suspicious;
      case 'spending_limit':
        return AlertType.spendingLimit;
      case 'warning':
        return AlertType.warning;
      case 'info':
        return AlertType.info;
      case 'alert':
        return AlertType.alert;
      default:
        return AlertType.sos;
    }
  }

  String toFirestore() {
    switch (this) {
      case AlertType.sos:
        return 'sos';
      case AlertType.suspicious:
        return 'suspicious';
      case AlertType.spendingLimit:
        return 'spending_limit';
      case AlertType.warning:
        return 'warning';
      case AlertType.alert:
        return 'alert';
      case AlertType.info:
        return 'info';
    }
  }
}
