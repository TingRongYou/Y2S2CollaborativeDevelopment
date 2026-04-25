import 'package:equatable/equatable.dart';
import '../../../domain/entities/financial_account.dart';

abstract class FinancialAccountState extends Equatable {
  @override
  List<Object?> get props => [];
}

class FinancialAccountInitial extends FinancialAccountState {}

class FinancialAccountLoading extends FinancialAccountState {}

class FinancialAccountLoaded extends FinancialAccountState {
  final FinancialAccount account;

  FinancialAccountLoaded(this.account);

  @override
  List<Object?> get props => [account];
}

class FinancialAccountError extends FinancialAccountState {
  final String message;

  FinancialAccountError(this.message);

  @override
  List<Object?> get props => [message];
}
