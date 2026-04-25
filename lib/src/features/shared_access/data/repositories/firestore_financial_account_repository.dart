import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/financial_account.dart';
import 'financial_account_repository.dart';

class FirestoreFinancialAccountRepository
    implements FinancialAccountRepository {
  final FirebaseFirestore firestore;

  FirestoreFinancialAccountRepository({required this.firestore});

  static const String _collectionName = "financial_account";
  static const String _usersCollection = "Users";

  // =================================================
  // ✅ CREATE ACCOUNT + LINK TO USER
  // =================================================
  Future<String> createAccountForElderly({
    required String elderlyUserId,
    double initialBalance = 0,
    double transactionLimit = 100,
  }) async {
    final accountRef = firestore.collection(_collectionName).doc();

    await accountRef.set({
      "userId": elderlyUserId,
      "balance": initialBalance,
      "transactionLimit": transactionLimit,
      "notificationsEnabled": true,
      "createdAt": FieldValue.serverTimestamp(),
    });

    // 🔗 Link accountId to user
    await firestore.collection(_usersCollection).doc(elderlyUserId).set({
      "financeAccountId": accountRef.id,
    }, SetOptions(merge: true));

    return accountRef.id;
  }

  // =================================================
  // ✅ GET ACCOUNT ID BY USER ID
  // =================================================
  Future<String?> getAccountIdByUserId(String elderlyUserId) async {
    final snap = await firestore
        .collection(_collectionName)
        .where("userId", isEqualTo: elderlyUserId)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) return null;
    return snap.docs.first.id;
  }

  // =================================================
  // ✅ STREAM ACCOUNT (REAL-TIME)
  // =================================================
  @override
  Stream<FinancialAccount> streamAccount(String accountId) {
    return firestore
        .collection(_collectionName)
        .doc(accountId)
        .snapshots()
        .where((doc) => doc.exists)
        .map((doc) => FinancialAccount.fromFirestore(doc));
  }

  // =================================================
  // ✅ ONE-TIME FETCH
  // =================================================
  @override
  Future<FinancialAccount?> getAccount(String accountId) async {
    final doc = await firestore
        .collection(_collectionName)
        .doc(accountId)
        .get();

    if (!doc.exists) return null;

    return FinancialAccount.fromFirestore(doc);
  }

  // =================================================
  // ✅ UPDATE ACCOUNT (GENERIC)
  // =================================================
  @override
  Future<void> updateAccount(
    String accountId,
    Map<String, dynamic> data,
  ) async {
    await firestore.collection(_collectionName).doc(accountId).update(data);
  }

  // =================================================
  // ✅ UPDATE DAILY TRANSACTION LIMIT
  // =================================================
  Future<void> updateDailyTransactionLimit(
    String accountId,
    double newLimit,
  ) async {
    await firestore.collection(_collectionName).doc(accountId).update({
      "transactionLimit": newLimit,
      "limitUpdatedAt": FieldValue.serverTimestamp(),
    });
  }
}
