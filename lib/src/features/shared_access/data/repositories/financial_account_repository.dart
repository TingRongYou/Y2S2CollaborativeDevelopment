import '../../domain/entities/financial_account.dart';

abstract class FinancialAccountRepository {
  /// One-time fetch (optional, keep it)
  Future<FinancialAccount?> getAccount(String accountId);

  /// 🔥 LIVE updates (THIS FIXES IMMEDIATE UI UPDATE)
  Stream<FinancialAccount> streamAccount(String accountId);

  /// Update any field inside the financial account
  Future<void> updateAccount(String accountId, Map<String, dynamic> data);
}
