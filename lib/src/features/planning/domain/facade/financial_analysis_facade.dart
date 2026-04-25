import '../entities/financial_entities.dart';
import '../entities/budget_analyzer.dart';
import '../../../shared_access/domain/entities/transaction.dart';
import '../../application/usecases/calculate_loan_simulation.dart';
import '../../../user/data/datasources/transaction_remote_datasource.dart';

class FinancialAnalysisFacade {
  // Dependencies
  final TransactionRemoteDataSource _repository;
  final BudgetAnalyzer _analyzer;
  final CalculateLoanSimulation _simulation;

  // Constructor
  FinancialAnalysisFacade({
    required TransactionRemoteDataSource repository,
    BudgetAnalyzer? analyzer,
    CalculateLoanSimulation? simulation,
  })  : _repository = repository,
        _analyzer = analyzer ?? BudgetAnalyzer(),
        _simulation = simulation ?? CalculateLoanSimulation();

  // 1. DATA PROCESSING (Analyzer)
  List<BreakdownItem> getSpendingBreakdown(List<TransactionItem> transactions) {
    return _analyzer.generateBreakdownReport(transactions);
  }

  CashFlowHealth getHealthStatus(List<TransactionItem> transactions) {
    return _analyzer.calculateHealth(transactions);
  }

  // 2. SIMULATION (Simulation Engine)
  LoanSimulationResult runLoanSimulation(double amount, double rate, int years) {
    return _simulation.execute(amount, rate, years);
  }

  // 3. DATA FETCHING (Repository)
  // ✅ FIXED: Changed to return a Stream and accept userId
  // This matches your 'streamUserTransactions' in the repository.
  Stream<List<TransactionItem>> streamTransactionHistory(String userId) {
    return _repository.streamUserTransactions(userId);
  }

  // -------------------------------------------------------
  // 4. SIMULATION HISTORY (New Features)
  // -------------------------------------------------------
  
  Future<void> saveSimulation(SimulationHistoryItem item, String userId) {
    return _repository.saveSimulation(item, userId);
  }

  Future<void> deleteSimulation(String docId) {
    return _repository.deleteSimulation(docId);
  }

  Stream<List<SimulationHistoryItem>> streamSimulationHistory(String userId) {
    return _repository.streamSimulationHistory(userId);
  }
}