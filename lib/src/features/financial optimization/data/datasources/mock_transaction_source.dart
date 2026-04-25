import '../../domain/entities/transaction_entity.dart';

class MockTransactionSource {
  // Simulating a database call
  Future<List<TransactionEntity>> fetchTransactions() async {
    // MOCK DATA
    return [
      TransactionEntity(
        id: '1', 
        merchant: 'Tesco Groceries', 
        amount: 150.0, 
        timestamp: DateTime.now().subtract(Duration(days: 1, hours: 10)), 
        category: 'Groceries'
      ),
      TransactionEntity(
        id: '2', 
        merchant: 'Petrol Station', 
        amount: 50.0, 
        timestamp: DateTime.now().subtract(Duration(days: 2, hours: 14)), 
        category: 'Transport'
      ),
    ];
  }
}