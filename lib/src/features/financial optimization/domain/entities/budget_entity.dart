class BudgetEntity {
  final double totalMonthlyLimit;
  final double totalMonthlySpent;
  final double dailyLimit;
  final double spentToday;
  final double dailyRecommendation;
  final double progressPercentage;
  final String? message; // Add this line

  BudgetEntity({
    required this.totalMonthlyLimit,
    required this.totalMonthlySpent,
    required this.dailyLimit,
    required this.spentToday,
    required this.dailyRecommendation,
    required this.progressPercentage,
    this.message, // Add this line
  });
}