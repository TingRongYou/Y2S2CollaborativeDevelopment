import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/weekly_report_entity.dart';
import '../../domain/repositories/transaction_repository.dart';

class GenerateWeeklyReportUseCase {
  final TransactionRepository repository;

  GenerateWeeklyReportUseCase(this.repository);

  // CHANGED: Added 'totalMonthlyLimit' parameter to calculate Budget Spikes
  Future<WeeklyReportEntity> execute(double totalMonthlyLimit) async {
    DateTime now = DateTime.now();
    DateTime weekStart = now.subtract(const Duration(days: 7));
    DateTime lastWeekStart = weekStart.subtract(const Duration(days: 7));

    // Get Data from Repository
    List<TransactionEntity> currentWeekTx = await repository.getTransactionsForPeriod(weekStart, now);
    List<TransactionEntity> previousWeekTx = await repository.getTransactionsForPeriod(lastWeekStart, weekStart);

    List<TransactionEntity> riskyTx = [];

    // --- NEW BUSINESS LOGIC: ADAPTIVE ANOMALY DETECTION ---
    
    // 1. Prepare Data: Filter expenses only (negative amounts)
    List<TransactionEntity> expenses = currentWeekTx.where((tx) => tx.amount < 0).toList();

    // 2. Calculate Average Transaction Value (ATV) for this week
    double totalExpenseValue = expenses.fold(0.0, (sum, tx) => sum + tx.amount.abs());
    double averageTransactionValue = expenses.isEmpty ? 0.0 : totalExpenseValue / expenses.length;

    for (var tx in expenses) {
      double absAmount = tx.amount.abs();

      // Rule A: The "Whale" Transaction (Statistical Outlier)
      // Logic: If a transaction is > 3x the average (and at least RM50 to avoid noise)
      bool isHighVsAverage = averageTransactionValue > 0 && 
                             absAmount > (averageTransactionValue * 3) && 
                             absAmount > 50.0;

      // Rule B: The "Budget Buster" (Sudden Spike)
      // Logic: If a single transaction consumes > 15% of the TOTAL monthly budget
      bool isBudgetSpike = totalMonthlyLimit > 0 && 
                           absAmount > (totalMonthlyLimit * 0.15);

      if (isHighVsAverage || isBudgetSpike) {
        riskyTx.add(tx);
      }
    }

    // --- BUSINESS LOGIC: TREND CALCULATION ---
    double currentTotal = totalExpenseValue; // Reused from above calculation
    
    double previousTotal = previousWeekTx
        .where((tx) => tx.amount < 0)
        .fold<double>(0, (sum, tx) => sum + tx.amount.abs());

    double diff = currentTotal - previousTotal;
    
    // Avoid division by zero
    double trend = previousTotal == 0 ? 0.0 : (diff / previousTotal) * 100;

    return WeeklyReportEntity(
      totalSpent: currentTotal,
      previousWeekSpent: previousTotal,
      trendPercentage: trend,
      riskyTransactions: riskyTx,
      isSafe: riskyTx.isEmpty,
    );
  }
}