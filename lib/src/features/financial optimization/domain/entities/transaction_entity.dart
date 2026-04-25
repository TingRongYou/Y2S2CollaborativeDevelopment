class TransactionEntity {
  final String id;
  final String merchant;
  final double amount; // Expenses are negative (e.g., -50.0), Income positive
  final DateTime timestamp;
  final String category;
  
  // NEW: Links this transaction to a specific goal (optional)
  final String? linkedGoalId;

  TransactionEntity({
    required this.id,
    required this.merchant,
    required this.amount,
    required this.timestamp,
    required this.category,
    this.linkedGoalId,
  });
}