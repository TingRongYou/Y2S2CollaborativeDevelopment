import 'package:cloud_firestore/cloud_firestore.dart';

class FinancialGoalEntity {
  final String id;
  final String title;
  final double targetAmount;
  final double currentSaved;
  final DateTime deadline;
  final bool isMainGoal;

  FinancialGoalEntity({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.currentSaved,
    required this.deadline,
    this.isMainGoal = false,
  });

  // Safe Double Parser Helper (Private)
  static double _parse(dynamic val) {
    if (val == null) return 0.0;
    if (val is int) return val.toDouble();
    if (val is double) return val;
    if (val is String) return double.tryParse(val) ?? 0.0;
    return 0.0;
  }

  // Monthly Savings Calculation
  double get monthlySavingNeeded {
    if (isCompleted) return 0.0;
    final now = DateTime.now();
    int monthsLeft = (deadline.year - now.year) * 12 + deadline.month - now.month;
    if (monthsLeft <= 0) monthsLeft = 1; 
    return (targetAmount - currentSaved) / monthsLeft;
  }

  double get progress => (targetAmount == 0) ? 0 : (currentSaved / targetAmount).clamp(0.0, 1.0);
  bool get isCompleted => progress >= 1.0;
  int calculateMonthsToReach(double monthlyIncome) {
    if (monthlyIncome <= 0) return 0;
    final double monthlyContribution = monthlyIncome * 0.15; 
    final double remaining = targetAmount - currentSaved;
    if (remaining <= 0) return 0;
    if (monthlyContribution <= 0) return 999; 
    return (remaining / monthlyContribution).ceil();
  }

  factory FinancialGoalEntity.fromMap(Map<String, dynamic> data, String id) {
    return FinancialGoalEntity(
      id: id,
      title: data['title'] ?? 'Untitled',
      // USE SAFE PARSING HERE
      targetAmount: _parse(data['targetAmount']),
      currentSaved: _parse(data['currentSaved']),
      deadline: (data['deadline'] as Timestamp?)?.toDate() ?? DateTime.now(), // Safe Date
      isMainGoal: data['isMainGoal'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'targetAmount': targetAmount,
      'currentSaved': currentSaved,
      'deadline': Timestamp.fromDate(deadline),
      'isMainGoal': isMainGoal,
    };
  }
}