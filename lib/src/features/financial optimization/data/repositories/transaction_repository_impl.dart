import '../../domain/repositories/transaction_repository.dart';
import '../../domain/entities/transaction_entity.dart';
import '../datasources/mock_transaction_source.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final MockTransactionSource dataSource;

  TransactionRepositoryImpl(this.dataSource);

  @override
  Future<List<TransactionEntity>> getTransactionsForPeriod(DateTime start, DateTime end) async {
    final allTransactions = await dataSource.fetchTransactions();
    
    // Fix: Ensure we handle potential nulls safely, though Entity fields should be non-nullable
    return allTransactions.where((tx) {
      return tx.timestamp.isAfter(start) && tx.timestamp.isBefore(end);
    }).toList();
  }
}