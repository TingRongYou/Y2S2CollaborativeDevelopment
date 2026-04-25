import 'package:flutter/material.dart';
import 'financial_entities.dart';
import '../../../shared_access/domain/entities/transaction.dart';

class BudgetAnalyzer {
  
  // ✅ Matches UML: +calculateCategoryPercentage()
  List<BreakdownItem> generateBreakdownReport(List<TransactionItem> transactions) {
    final Map<String, List<TransactionItem>> grouped = {};
    double totalSpending = 0;

    // 1. Group Data
    for (var t in transactions) {
      if (t.amount >= 0) continue; // Skip Income
      
      String key = t.icon.isEmpty ? "Others" : (t.icon[0].toUpperCase() + t.icon.substring(1));
      if (!grouped.containsKey(key)) grouped[key] = [];
      grouped[key]!.add(t);
      totalSpending += t.amount.abs();
    }

    if (totalSpending == 0) return [];

    // 2. Calculate Percentages & Create DTOs
    final List<BreakdownItem> report = grouped.entries.map((entry) {
      double catTotal = entry.value.fold(0.0, (sum, item) => sum + item.amount.abs());
      
      return BreakdownItem(
        categoryName: entry.key,
        totalAmount: catTotal,
        percentage: (catTotal / totalSpending) * 100,
        color: _getCategoryColor(entry.key),
        transactions: entry.value,
      );
    }).toList();

    // 3. Sort (Logic belongs here, not UI)
    report.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));

    return report;
  }

  // ✅ Matches UML: +determineHealthLevel()
  CashFlowHealth calculateHealth(List<TransactionItem> transactions) {
    double income = 0;
    double expense = 0;

    for (var t in transactions) {
      if (t.amount >= 0) income += t.amount;
      else expense += t.amount.abs();
    }

    double surplus = income - expense;
    double score = (income > 0) ? (surplus / income) : 0.0;
    if (score < 0) score = 0.0;
    if (score > 1.0) score = 1.0;

    // Determine Status Enum
    HealthStatus status = HealthStatus.overspending;
    if (score >= 0.7) status = HealthStatus.healthy;
    else if (score >= 0.3) status = HealthStatus.moderate;

    return CashFlowHealth(
      income: income, 
      expense: expense, 
      surplus: surplus, 
      healthScore: score,
      status: status // ✅ Return the Enum
    );
  }

  Color _getCategoryColor(String key) {
    // Basic logic for colors
    switch (key.toLowerCase()) {
      case 'food': return Colors.orange;
      case 'pharmacy': return Colors.blue;
      case 'store': return Colors.green;
      case 'payment': return Colors.pink;
      case 'subscription': return Colors.purple;
      default: return Colors.grey;
    }
  }
}