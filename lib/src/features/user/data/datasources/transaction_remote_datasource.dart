import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../shared_access/domain/entities/transaction.dart';
import '../../../planning/domain/entities/financial_entities.dart';  

class TransactionRemoteDataSource {
  final FirebaseFirestore firestore;

  TransactionRemoteDataSource(this.firestore);

  Stream<List<TransactionItem>> streamUserTransactions(String userId) {
    return firestore
        .collection("transaction")
        .where("userId", isEqualTo: userId)
        .orderBy("timestamp", descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TransactionItem.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> addTransaction(Map<String, dynamic> data) async {
    await firestore.collection("transaction").add(data);
  }

  Stream<double> balanceStream(String financeAccountId) {
    return firestore
        .collection("financial_account")
        .doc(financeAccountId)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) return 0.0;
          return (snapshot.data()?["balance"] ?? 0).toDouble();
        });
  }

    // ---------------- ✅ NEW HISTORY METHODS (ADD THESE) ----------------
  Future<void> saveSimulation(SimulationHistoryItem item, String userId) async {
    // Converts the object to JSON and sends to Firestore
    await firestore.collection('simulation_history').add(item.toMap(userId));
  }

  Future<void> deleteSimulation(String docId) async {
    await firestore.collection('simulation_history').doc(docId).delete();
  }

  Stream<List<SimulationHistoryItem>> streamSimulationHistory(String userId) {
    return firestore
        .collection('simulation_history')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SimulationHistoryItem.fromMap(doc.data(), doc.id))
            .toList());
  }
  
  Future<Map<String, dynamic>> getFinancialAccount(String accountId) async {
    final doc = await firestore
        .collection('financial_account')
        .doc(accountId)
        .get();

    return doc.data() ?? {};
  }
}
