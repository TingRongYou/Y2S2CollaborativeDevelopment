part of 'financial_bloc.dart';

abstract class FinancialEvent extends Equatable {
  const FinancialEvent();
  @override
  List<Object> get props => [];
}

class LoadFinancialDashboard extends FinancialEvent {}

class CalculateLoanSimulationEvent extends FinancialEvent {
  final double amount;
  final double rate;
  final int years;
  final String userId;

  const CalculateLoanSimulationEvent(this.amount, this.rate, this.years, this.userId);
  @override
  List<Object> get props => [amount, rate, years, userId];
}

class ClearSimulationEvent extends FinancialEvent {}

// 1. Start listening to history (Real-time)
class SubscribeToHistoryEvent extends FinancialEvent {
  final String userId;
  const SubscribeToHistoryEvent(this.userId);
  @override
  List<Object> get props => [userId];
}

// 2. Save a specific simulation result
class SaveSimulationEvent extends FinancialEvent {
  final SimulationHistoryItem item;
  final String userId;
  const SaveSimulationEvent(this.item, this.userId);
  @override
  List<Object> get props => [item, userId];
}

// 3. Delete a history item
class DeleteHistoryEvent extends FinancialEvent {
  final String docId;
  const DeleteHistoryEvent(this.docId);
  @override
  List<Object> get props => [docId];
}

