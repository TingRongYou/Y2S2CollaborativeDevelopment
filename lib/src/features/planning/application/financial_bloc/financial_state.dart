part of 'financial_bloc.dart';

enum FinancialStatus { initial, loading, success, failure }

class FinancialState extends Equatable {
  final FinancialStatus status;
  // ✅ FIXED: Changed TransactionRecord to TransactionItem
  // (The class from your shared_access folder)
  final List<TransactionItem> transactions; 
  final CashFlowHealth? healthData;
  final LoanSimulationResult? simulationResult;
  final List<SimulationHistoryItem> history;

  const FinancialState({
    this.status = FinancialStatus.initial,
    this.transactions = const [],
    this.history = const [],
    this.healthData,
    this.simulationResult,
  });

  FinancialState copyWith({
    FinancialStatus? status,
    List<TransactionItem>? transactions,
    List<SimulationHistoryItem>? history,
    CashFlowHealth? healthData,
    LoanSimulationResult? simulationResult,
  }) {
    return FinancialState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      history: history ?? this.history,
      healthData: healthData ?? this.healthData,
      simulationResult: simulationResult ?? this.simulationResult,
    );
  }

  @override
  List<Object?> get props => [status, transactions, healthData, simulationResult, history];
}