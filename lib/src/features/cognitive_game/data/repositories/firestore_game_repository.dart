import '../../domain/entities/game_session.dart';
import '../../domain/entities/currency_rate.dart';
import '../../domain/entities/game_item.dart';
import '../../domain/entities/memory_item.dart'; // ✅ Import this
import '../../domain/entities/budget_scenario.dart';
import '../../domain/repositories/game_repository.dart';
import '../datasources/game_remote_datasource.dart';

class FirestoreGameRepository implements GameRepository {
  final GameRemoteDataSource remoteDataSource;

  FirestoreGameRepository(this.remoteDataSource);

  @override
  Future<void> saveGameSession(GameSession session) {
    return remoteDataSource.saveSession(session.toJson());
  }

  @override
  Stream<List<GameSession>> streamUserGameHistory(String userId) {
    return remoteDataSource.streamHistory(userId).map((snapshot) {
      return snapshot.docs
          .map(
            (doc) =>
                GameSession.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    });
  }

  @override
  Future<List<CurrencyRate>> getCurrencyRates() =>
      remoteDataSource.fetchCurrencyRates();

  @override
  Future<List<GameItem>> getNeedWantItems() =>
      remoteDataSource.fetchNeedWantItems();

  // ✅ NEW: Memory Items Implementation
  @override
  Future<List<MemoryItem>> getMemoryItems() =>
      remoteDataSource.fetchMemoryItems();

  @override
  Future<List<BudgetScenario>> getBudgetScenarios() =>
      remoteDataSource.fetchBudgetScenarios();
}
