import '../../domain/entities/budget_entity.dart';
import '../../domain/repositories/financial_repository.dart';

class GetDashboardDataUseCase {
  final FinancialRepository repository;

  GetDashboardDataUseCase(this.repository);

  Future<BudgetEntity> execute() async {
    return await repository.getBudgetOverview();
  }
}