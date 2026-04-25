import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/budget_entity.dart';
import '../../domain/entities/financial_goal_entity.dart';
import '../../domain/entities/subscription_entity.dart';
import '../../domain/repositories/financial_repository.dart';

// EVENTS
abstract class FinOptEvent {}
class LoadDashboard extends FinOptEvent {}
class LoadGoals extends FinOptEvent {}
class LoadSubscriptions extends FinOptEvent {}
class AddGoalEvent extends FinOptEvent {
  final FinancialGoalEntity goal;
  AddGoalEvent(this.goal);
}

// STATES
abstract class FinOptState {}
class FinOptLoading extends FinOptState {}
class FinOptError extends FinOptState { final String message; FinOptError(this.message); }

class DashboardLoaded extends FinOptState {
  final BudgetEntity budget;
  DashboardLoaded(this.budget);
}
class GoalsLoaded extends FinOptState {
  final List<FinancialGoalEntity> goals;
  GoalsLoaded(this.goals);
}
class SubscriptionsLoaded extends FinOptState {
  final List<SubscriptionEntity> subscriptions;
  SubscriptionsLoaded(this.subscriptions);
}

// BLOC
class FinancialOptimizationBloc extends Bloc<FinOptEvent, FinOptState> {
  final FinancialRepository repository;

  FinancialOptimizationBloc(this.repository) : super(FinOptLoading()) {
    
    on<LoadDashboard>((event, emit) async {
      emit(FinOptLoading());
      try {
        final budget = await repository.getBudgetOverview();
        emit(DashboardLoaded(budget));
      } catch (e) {
        emit(FinOptError(e.toString()));
      }
    });

    on<LoadGoals>((event, emit) async {
      emit(FinOptLoading());
      try {
        final goals = await repository.getFinancialGoals();
        emit(GoalsLoaded(goals));
      } catch (e) {
        emit(FinOptError(e.toString()));
      }
    });

    on<AddGoalEvent>((event, emit) async {
      try {
        emit(FinOptLoading());
        await repository.addFinancialGoal(event.goal);
        add(LoadGoals()); 
      } catch (e) {
        emit(FinOptError("Failed to add goal"));
      }
    });

    on<LoadSubscriptions>((event, emit) async {
      emit(FinOptLoading());
      try {
        final subs = await repository.getSubscriptions();
        emit(SubscriptionsLoaded(subs));
      } catch (e) {
        emit(FinOptError(e.toString()));
      }
    });
  }
}