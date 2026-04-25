import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionItem {
  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final String icon;
  final DateTime timestamp;
  final String userId;
  final bool isFixed; //new added

  TransactionItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.icon,
    required this.timestamp,
    required this.userId,
    this.isFixed = false, // new added
  });

  factory TransactionItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return TransactionItem(
      id: doc.id,
      title: data['title'],
      subtitle: data['subtitle'],
      amount: (data['amount'] as num).toDouble(),
      icon: data['icon'],
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      userId: data['userId'],
      isFixed: data['isFixed'] ?? false, //new added
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'subtitle': subtitle,
      'amount': amount,
      'icon': icon,
      'timestamp': Timestamp.fromDate(timestamp),
      'userId': userId,
      'isFixed': isFixed, // new added
    };
  }

  factory TransactionItem.fromMap(Map<String, dynamic> data, String docId) {
    return TransactionItem(
      id: docId,
      title: data['title'] ?? '',
      subtitle: data['subtitle'] ?? '',
      amount: (data['amount'] as num).toDouble(),
      icon: data['icon'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      userId: data['userId'] ?? '',
      isFixed: data['isFixed'] ?? false, // new added
    );
  }
}
