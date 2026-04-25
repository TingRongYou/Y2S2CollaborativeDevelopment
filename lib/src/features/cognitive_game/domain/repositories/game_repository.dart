import '../entities/game_session.dart';
import '../entities/currency_rate.dart';
import '../entities/game_item.dart';
import '../entities/budget_scenario.dart';
import '../entities/memory_item.dart'; // ✅ ADD THIS IMPORT

abstract class GameRepository {
  Future<void> saveGameSession(GameSession session);
  Stream<List<GameSession>> streamUserGameHistory(String userId);

  Future<List<CurrencyRate>> getCurrencyRates();
  Future<List<GameItem>> getNeedWantItems();

  // ✅ Now this will work
  Future<List<MemoryItem>> getMemoryItems();

  Future<List<BudgetScenario>> getBudgetScenarios();
}
