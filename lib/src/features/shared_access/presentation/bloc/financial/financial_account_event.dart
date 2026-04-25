import 'package:equatable/equatable.dart';

abstract class FinancialAccountEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Load account data for logged-in user
class LoadFinancialAccount extends FinancialAccountEvent {
  final String accountId;

  LoadFinancialAccount(this.accountId);

  @override
  List<Object?> get props => [accountId];
}

/// 🔥 NEW: Update daily transaction limit
/// Used when user APPROVES recommended daily budget
class UpdateDailyTransactionLimit extends FinancialAccountEvent {
  final String accountId;
  final double newLimit;

  UpdateDailyTransactionLimit({
    required this.accountId,
    required this.newLimit,
  });

  @override
  List<Object?> get props => [accountId, newLimit];
}
