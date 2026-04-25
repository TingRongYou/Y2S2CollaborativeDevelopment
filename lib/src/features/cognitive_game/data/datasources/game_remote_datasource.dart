import 'package:cloud_firestore/cloud_firestore.dart';
// If you decided NOT to use the HTTP API, you can remove 'package:http/http.dart'
// But keeping it doesn't hurt if you add it to pubspec.yaml later.

// ✅ ENTITY IMPORTS
import '../../domain/entities/currency_rate.dart';
import '../../domain/entities/game_item.dart';
import '../../domain/entities/memory_item.dart'; // ✅ Fixed Import
import '../../domain/entities/budget_scenario.dart';

class GameRemoteDataSource {
  final FirebaseFirestore firestore;

  GameRemoteDataSource(this.firestore);

  // =======================================================
  // 1. GAME HISTORY (Save & Load)
  // =======================================================

  Future<void> saveSession(Map<String, dynamic> sessionData) async {
    try {
      await firestore.collection('game_sessions').add(sessionData);
    } catch (e) {
      throw Exception("Failed to save session: $e");
    }
  }

  Stream<QuerySnapshot> streamHistory(String userId) {
    return firestore
        .collection('game_sessions')
        .where('userId', isEqualTo: userId)
        .orderBy('playedAt', descending: true)
        .snapshots();
  }

  // =======================================================
  // 2. CURRENCY EXCHANGE GAME
  // =======================================================

  Future<List<CurrencyRate>> fetchCurrencyRates() async {
    try {
      final snapshot = await firestore.collection('currency_rates').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['code'] = data['code'] ?? doc.id; // Use Doc ID as code if missing
        return CurrencyRate.fromMap(data);
      }).toList();
    } catch (e) {
      print("Error fetching currency rates: $e");
      return []; // Returns empty list so Strategy uses Backup
    }
  }

  // =======================================================
  // 3. NEED VS WANT GAME
  // =======================================================

  Future<List<GameItem>> fetchNeedWantItems() async {
    try {
      final snapshot = await firestore.collection('game_items').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return GameItem.fromMap(data);
      }).toList();
    } catch (e) {
      print("Error fetching need/want items: $e");
      return [];
    }
  }

  // =======================================================
  // 4. MEMORY CHALLENGE GAME (✅ The New Part)
  // =======================================================

  Future<List<MemoryItem>> fetchMemoryItems() async {
    try {
      final snapshot = await firestore.collection('memory_items').get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id; // Capture Document ID
        return MemoryItem.fromMap(data);
      }).toList();
    } catch (e) {
      print("Error fetching memory items: $e");
      return [];
    }
  }

  // =======================================================
  // 5. BUDGET CHALLENGE GAME
  // =======================================================

  Future<List<BudgetScenario>> fetchBudgetScenarios() async {
    try {
      final snapshot = await firestore.collection('budget_scenarios').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return BudgetScenario.fromMap(data);
      }).toList();
    } catch (e) {
      print("Error fetching budget scenarios: $e");
      return [];
    }
  }
}
