import '../../domain/entities/transaction.dart';
import '../../../user/data/datasources/transaction_remote_datasource.dart';

class TransactionRepository {
  final TransactionRemoteDataSource remote;

  TransactionRepository(this.remote);

  // =============================
  // STREAM TRANSACTIONS
  // =============================
  Stream<List<TransactionItem>> streamTransactions(String userId) {
    return remote.streamUserTransactions(userId);
  }

  // =============================
  // ADD TRANSACTION
  // =============================
  Future<void> addTransaction(TransactionItem item) {
    return remote.addTransaction(item.toJson());
  }

  // =============================
  // 🔥 NEW: FETCH FINANCIAL ACCOUNT
  // =============================
  Future<Map<String, dynamic>> getFinancialAccount(String accountId) {
    return remote.getFinancialAccount(accountId);
  }
}
