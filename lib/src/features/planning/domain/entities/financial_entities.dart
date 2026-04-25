import 'package:flutter/material.dart'; // Required for Color type
import '../../../shared_access/domain/entities/transaction.dart';

// ✅ 1. NEW: Enum for Health Status (Matches your UML)
enum HealthStatus { healthy, moderate, overspending }

// ✅ 2. UPDATED: CashFlowHealth now includes the 'status' enum
class CashFlowHealth {
  final double income;
  final double expense;
  final double surplus;
  final double healthScore; // 0.0 to 1.0
  final HealthStatus status; // <-- Added this field

  CashFlowHealth({
    required this.income,
    required this.expense,
    required this.surplus,
    required this.healthScore,
    required this.status,
  });
}

// ✅ 3. NEW: BreakdownItem
// This holds the data for the Pie Chart and List.
// We created this so the UI doesn't have to calculate percentages itself.
class BreakdownItem {
  final String categoryName;
  final double totalAmount;
  final double percentage;
  final Color color;
  
  // ✅ FIXED: Changed from List<dynamic> to List<TransactionItem>
  final List<TransactionItem> transactions; 

  BreakdownItem({
    required this.categoryName,
    required this.totalAmount,
    required this.percentage,
    required this.color,
    required this.transactions,
  });
}

// ✅ 4. UNCHANGED: LoanSimulationResult
class LoanSimulationResult {
  final double monthlyPayment;
  final double totalInterest;
  final double totalPayment;
  final DateTime payoffDate;

  LoanSimulationResult({
    required this.monthlyPayment,
    required this.totalInterest,
    required this.totalPayment,
    required this.payoffDate,
  });
}

// ✅ NEW: History Item Entity
class SimulationHistoryItem {
  final String? id; // Firestore Doc ID (null when creating)
  final double amount;
  final double rate;
  final int years;
  final double monthlyPayment;
  final DateTime timestamp;

  SimulationHistoryItem({
    this.id,
    required this.amount,
    required this.rate,
    required this.years,
    required this.monthlyPayment,
    required this.timestamp,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap(String userId) {
    return {
      'userId': userId,
      'amount': amount,
      'rate': rate,
      'years': years,
      'monthlyPayment': monthlyPayment,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // Create from Firestore
  factory SimulationHistoryItem.fromMap(Map<String, dynamic> map, String docId) {
    return SimulationHistoryItem(
      id: docId,
      amount: (map['amount'] ?? 0).toDouble(),
      rate: (map['rate'] ?? 0).toDouble(),
      years: (map['years'] ?? 0).toInt(),
      monthlyPayment: (map['monthlyPayment'] ?? 0).toDouble(),
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}