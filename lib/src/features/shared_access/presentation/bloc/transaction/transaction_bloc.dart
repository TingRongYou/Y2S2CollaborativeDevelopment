import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'transaction_event.dart';
import 'transaction_state.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../application/usecases/notify_spending_alert.dart';
import '../../../domain/entities/transaction.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionRepository repository;
  final NotifySpendingAlert notifySpendingAlert;

  TransactionBloc(this.repository, {required this.notifySpendingAlert})
    : super(TransactionInitial()) {
    on<LoadTransactions>(_onLoad, transformer: restartable());
  }

  Future<void> _onLoad(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    emit(TransactionLoading());

    await emit.forEach<List<TransactionItem>>(
      repository.streamTransactions(event.userId),
      onData: (transactions) {
        _processDailySpending(
          elderlyUserId: event.userId,
          transactions: transactions,
        );
        return TransactionLoaded(transactions);
      },
      onError: (error, _) => TransactionError(error.toString()),
    );
  }

  // =======================================================
  // 💰 DAILY SPENDING CHECK (OPTION B – FINAL & CORRECT)
  // =======================================================
  Future<void> _processDailySpending({
    required String elderlyUserId,
    required List<TransactionItem> transactions,
  }) async {
    // 1️⃣ Fetch spending limit
    final accountDoc = await FirebaseFirestore.instance
        .collection('financial_account')
        .doc(elderlyUserId)
        .get();

    if (!accountDoc.exists) return;

    final double spendingLimit = (accountDoc['transactionLimit'] as num)
        .toDouble();

    // 2️⃣ Calculate TODAY’s total spending
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    double totalSpentToday = 0;

    for (final t in transactions) {
      // Expense only (negative value)
      if (t.amount >= 0) continue;

      if (t.timestamp.isAfter(todayStart)) {
        totalSpentToday += t.amount.abs();
      }
    }

    // 3️⃣ Trigger Option B spending alert (status-style)
    if (totalSpentToday > spendingLimit) {
      await notifySpendingAlert.call(
        elderlyUserId: elderlyUserId,
        totalSpent: totalSpentToday,
      );
    }
  }
}
