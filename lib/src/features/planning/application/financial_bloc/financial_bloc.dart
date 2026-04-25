import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/financial_entities.dart';
import '../../domain/facade/financial_analysis_facade.dart';
import '../../../shared_access/domain/entities/transaction.dart';

part 'financial_event.dart';
part 'financial_state.dart';

class FinancialBloc extends Bloc<FinancialEvent, FinancialState> {
  // ✅ The Bloc now uses the Facade "Gatekeeper"
  final FinancialAnalysisFacade facade;

  FinancialBloc({required this.facade}) : super(const FinancialState()) {
    on<LoadFinancialDashboard>(_onLoadDashboard);
    on<CalculateLoanSimulationEvent>(_onCalculateLoan);

    on<SaveSimulationEvent>(_onSaveSimulation);
    on<DeleteHistoryEvent>(_onDeleteHistory);
    on<SubscribeToHistoryEvent>(_onSubscribeHistory);

    // ✅ NEW: Handle the Clear Event
    on<ClearSimulationEvent>((event, emit) {
      emit(FinancialState(
        status: state.status,
        transactions: state.transactions,
        healthData: state.healthData,
        simulationResult: null, // 🗑️ Explicitly wipe it out
      ));
    });
  }

  Future<void> _onLoadDashboard(LoadFinancialDashboard event, Emitter<FinancialState> emit) async {
    emit(state.copyWith(status: FinancialStatus.loading));
    try {
      // In a real app, you might fetch data here via facade.fetchHistoricalReports()
      // For now, we assume data comes from the Shared Transaction Bloc in the UI
      emit(state.copyWith(status: FinancialStatus.success));
    } catch (_) {
      emit(state.copyWith(status: FinancialStatus.failure));
    }
  }

  Future<void> _onCalculateLoan(
    CalculateLoanSimulationEvent event, 
    Emitter<FinancialState> emit
  ) async {
    // 1. Ask Facade to Calculate
    final result = facade.runLoanSimulation(
      event.amount, 
      event.rate, 
      event.years
    );

    // 2. ✅ AUTO-SAVE: Create the item and save it immediately
    final historyItem = SimulationHistoryItem(
      amount: event.amount,
      rate: event.rate,
      years: event.years,
      monthlyPayment: result.monthlyPayment,
      timestamp: DateTime.now(),
    );

    // We don't await this because we want to show the result fast.
    // The history list will update automatically via the stream anyway.
    facade.saveSimulation(historyItem, event.userId);

    // 3. Emit the Result to the UI
    emit(state.copyWith(simulationResult: result));
  }
  
  // 1. SAVE
  Future<void> _onSaveSimulation(SaveSimulationEvent event, Emitter<FinancialState> emit) async {
    await facade.saveSimulation(event.item, event.userId);
    // No emit needed; the stream below will update the list automatically!
  }

  // 2. DELETE
  Future<void> _onDeleteHistory(DeleteHistoryEvent event, Emitter<FinancialState> emit) async {
    await facade.deleteSimulation(event.docId);
  }

  // 3. STREAM (Real-time Listener)
  Future<void> _onSubscribeHistory(SubscribeToHistoryEvent event, Emitter<FinancialState> emit) async {
    await emit.forEach<List<SimulationHistoryItem>>(
      facade.streamSimulationHistory(event.userId),
      onData: (historyList) {
        // ✅ Print success
        print("✅ BLOC: Found ${historyList.length} items for user ${event.userId}");
        return state.copyWith(history: historyList);
      },
      onError: (error, stackTrace) {
        // 🚨 THIS WILL REVEAL THE PROBLEM
        print("❌ FIREBASE ERROR: $error");
        return state;
      },
    );
  }
}