import 'package:cloud_firestore/cloud_firestore.dart';

class Recommendation {
  final String id;

  final String elderlyUserId;
  final String accountId;

  final Map<String, dynamic> recommendedBy; // { userId, name }

  final double amount;
  final String? note;

  final String status; // pending | approved | rejected

  final Timestamp? createdAt;
  final Timestamp? reviewedAt;

  final Map<String, dynamic>? reviewedBy; // { userId, name }
  final double? appliedLimit;

  Recommendation({
    required this.id,
    required this.elderlyUserId,
    required this.accountId,
    required this.recommendedBy,
    required this.amount,
    required this.note,
    required this.status,
    required this.createdAt,
    required this.reviewedAt,
    required this.reviewedBy,
    required this.appliedLimit,
  });

  factory Recommendation.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};

    return Recommendation(
      id: doc.id,
      elderlyUserId: (data['elderlyUserId'] ?? '').toString(),
      accountId: (data['accountId'] ?? '').toString(),
      recommendedBy:
          (data['recommendedBy'] as Map?)?.cast<String, dynamic>() ?? {},
      amount: (data['amount'] is num)
          ? (data['amount'] as num).toDouble()
          : 0.0,
      note: data['note']?.toString(),
      status: (data['status'] ?? 'pending').toString(),
      createdAt: data['createdAt'] as Timestamp?,
      reviewedAt: data['reviewedAt'] as Timestamp?,
      reviewedBy: (data['reviewedBy'] as Map?)?.cast<String, dynamic>(),
      appliedLimit: (data['appliedLimit'] is num)
          ? (data['appliedLimit'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'elderlyUserId': elderlyUserId,
      'accountId': accountId,
      'recommendedBy': recommendedBy,
      'amount': amount,
      'note': note,
      'status': status,
      'createdAt': createdAt,
      'reviewedAt': reviewedAt,
      'reviewedBy': reviewedBy,
      'appliedLimit': appliedLimit,
    };
  }
}
