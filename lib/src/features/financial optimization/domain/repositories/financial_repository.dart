import '../entities/budget_entity.dart';
import '../entities/financial_goal_entity.dart';
import '../entities/subscription_entity.dart';

abstract class FinancialRepository {
  Future<BudgetEntity> getBudgetOverview();
  Future<List<SubscriptionEntity>> getSubscriptions();
  Future<List<FinancialGoalEntity>> getFinancialGoals();
  Future<void> addFinancialGoal(FinancialGoalEntity goal);
}