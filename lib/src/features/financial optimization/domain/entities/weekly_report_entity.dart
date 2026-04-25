import 'transaction_entity.dart';

class WeeklyReportEntity {
  final double totalSpent;
  final double previousWeekSpent;
  final double trendPercentage;
  final List<TransactionEntity> riskyTransactions;
  final bool isSafe;

  WeeklyReportEntity({
    required this.totalSpent,
    required this.previousWeekSpent,
    required this.trendPercentage,
    required this.riskyTransactions,
    required this.isSafe,
  });
}