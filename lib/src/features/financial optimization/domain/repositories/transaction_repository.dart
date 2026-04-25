import '../entities/transaction_entity.dart';

// Interface only: Defines 'how' we get data, but not the implementation.
abstract class TransactionRepository {
  Future<List<TransactionEntity>> getTransactionsForPeriod(DateTime start, DateTime end);
}