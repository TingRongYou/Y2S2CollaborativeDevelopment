import 'package:flutter_bloc/flutter_bloc.dart';

import 'financial_account_event.dart';
import 'financial_account_state.dart';
import '../../../data/repositories/financial_account_repository.dart';

class FinancialAccountBloc
    extends Bloc<FinancialAccountEvent, FinancialAccountState> {
  final FinancialAccountRepository repository;

  FinancialAccountBloc({required this.repository})
    : super(FinancialAccountInitial()) {
    // 🔥 REAL-TIME ACCOUNT STREAM
    on<LoadFinancialAccount>(_onLoadAccount);

    // ✅ UPDATE DAILY TRANSACTION LIMIT (FROM RECOMMENDATION)
    on<UpdateDailyTransactionLimit>(_onUpdateDailyLimit);
  }

  // =========================
  // STREAM ACCOUNT
  // =========================
  Future<void> _onLoadAccount(
    LoadFinancialAccount event,
    Emitter<FinancialAccountState> emit,
  ) async {
    emit(FinancialAccountLoading());

    await emit.forEach(
      repository.streamAccount(event.accountId),
      onData: (account) => FinancialAccountLoaded(account),
      onError: (error, _) => FinancialAccountError(error.toString()),
    );
  }

  // =========================
  // UPDATE DAILY LIMIT
  // =========================
  Future<void> _onUpdateDailyLimit(
    UpdateDailyTransactionLimit event,
    Emitter<FinancialAccountState> emit,
  ) async {
    try {
      await repository.updateAccount(event.accountId, {
        "transactionLimit": event.newLimit,
      });
      // ✅ Stream updates UI automatically
    } catch (e) {
      emit(FinancialAccountError(e.toString()));
    }
  }
}
