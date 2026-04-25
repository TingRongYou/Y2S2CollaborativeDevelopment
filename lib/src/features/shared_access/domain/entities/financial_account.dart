import 'package:cloud_firestore/cloud_firestore.dart';

class FinancialAccount {
  /// 🔑 Firestore document ID (REQUIRED for updates)
  final String documentId;

  final double balance;
  final String cardTier;
  final String cardNumber;
  final double transactionLimit;
  final bool notificationsEnabled;

  /// ✅ Needed for View Card Details
  final Timestamp? createdAt;

  FinancialAccount({
    required this.documentId,
    required this.balance,
    required this.cardTier,
    required this.cardNumber,
    required this.transactionLimit,
    required this.notificationsEnabled,
    this.createdAt,
  });

  // =========================================================
  // ✅ FACTORY: Create from Firestore DocumentSnapshot
  // =========================================================
  factory FinancialAccount.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return FinancialAccount(
      documentId: doc.id,
      balance: (data["balance"] ?? 0).toDouble(),
      cardTier: data["cardTier"] ?? "",
      cardNumber: data["cardNumber"] ?? "",
      transactionLimit: (data["transactionLimit"] ?? 0).toDouble(),
      notificationsEnabled: data["notificationsEnabled"] ?? true,
      createdAt: data["createdAt"] as Timestamp?,
    );
  }

  // =========================================================
  // ✅ MAP for Firestore updates (NO documentId here)
  // =========================================================
  Map<String, dynamic> toMap() {
    return {
      "balance": balance,
      "cardTier": cardTier,
      "cardNumber": cardNumber,
      "transactionLimit": transactionLimit,
      "notificationsEnabled": notificationsEnabled,
      "createdAt": createdAt,
    };
  }
}
