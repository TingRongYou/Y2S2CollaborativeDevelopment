import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ABSOLUTE IMPORTS
import 'package:finguard/src/features/financial optimization/domain/entities/budget_entity.dart';
import 'package:finguard/src/features/financial optimization/domain/entities/financial_goal_entity.dart';
import 'package:finguard/src/features/financial optimization/domain/entities/subscription_entity.dart';
import 'package:finguard/src/features/financial optimization/domain/repositories/financial_repository.dart';

class FirestoreFinancialRepository implements FinancialRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FirestoreFinancialRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  String get _userId {
    final user = _auth.currentUser;
    if (user == null) throw Exception("User is not logged in");
    return user.uid;
  }

  // Get current User object to find financeAccountId
  Future<String> get _financeAccountId async {
    final userDoc = await _firestore.collection('users').doc(_userId).get();
    if (!userDoc.exists) return '';
    return userDoc.data()?['financeAccountId'] ?? '';
  }

  double _safeDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // ==============================================================================
  // 1. BUDGET OVERVIEW
  // ==============================================================================
  @override
  Future<BudgetEntity> getBudgetOverview() async {
    try {
      final txSnapshot = await _firestore
          .collection('transaction')
          .where('userId', isEqualTo: _userId)
          .get();

      double allIncome = 0.0;
      double allCashFlow = 0.0;
      double totalFixedExpenses = 0.0;
      double calculatedSpentToday = 0.0;
      String warningMessage = "";
      
      final now = DateTime.now();

      for (var doc in txSnapshot.docs) {
        final data = doc.data();
        final String icon = (data['icon'] ?? '').toString().toLowerCase();
        final double amount = _safeDouble(data['amount']);
        final bool isFixed = data['isFixed'] ?? false; 
        
        DateTime? txDate;
        if (data['timestamp'] is Timestamp) txDate = (data['timestamp'] as Timestamp).toDate();
        if (txDate == null) continue;

        bool isCurrentMonth = txDate.year == now.year && txDate.month == now.month;
        bool isToday = isCurrentMonth && txDate.day == now.day;

        if (!isCurrentMonth) continue;

        if (icon == 'income') allIncome += amount.abs();
        else if (icon == 'cash_flow') allCashFlow += amount.abs();
        else if (isFixed) totalFixedExpenses += amount.abs();

        bool isExpense = icon != 'income' && icon != 'cash_flow' && icon != 'saving';
        if (isToday && isExpense && !isFixed) calculatedSpentToday += amount.abs();
      }

      // Requirement 2: Income < Fixed Expense
      if ((allIncome + allCashFlow) < totalFixedExpenses) {
        warningMessage = "Your fixed expenses exceed your income. Please manage your fixed expenses in the subscription list.";
      }

      final goalSnapshot = await _firestore.collection('users').doc(_userId).collection('financial_goals').get();
      final goals = goalSnapshot.docs
          .map((doc) => FinancialGoalEntity.fromMap(doc.data(), doc.id))
          .where((g) => !g.isCompleted).toList();

      double totalGoalMonthlyNeed = 0.0;
      for (var goal in goals) totalGoalMonthlyNeed += goal.monthlySavingNeeded;

      double disposableWithGoals = (allIncome + allCashFlow) - (totalFixedExpenses + totalGoalMonthlyNeed);
      double dailyWithGoals = (disposableWithGoals * 0.85) / 30;

      double finalDailyRec;

      // Requirement 1: Daily Rec < 10
      if (dailyWithGoals < 10) {
        double disposableNoGoals = (allIncome + allCashFlow) - totalFixedExpenses;
        finalDailyRec = (disposableNoGoals * 0.85) / 30;
        warningMessage = "Daily budget was too low, so financial goals were excluded. Better re-manage your goals!";
      } else {
        finalDailyRec = dailyWithGoals;
      }

      if (finalDailyRec < 0) finalDailyRec = 0;

      return BudgetEntity(
        totalMonthlyLimit: finalDailyRec * 30,
        totalMonthlySpent: 0.0,
        dailyLimit: finalDailyRec,
        spentToday: calculatedSpentToday,
        dailyRecommendation: finalDailyRec,
        progressPercentage: (finalDailyRec == 0) ? 0.0 : (calculatedSpentToday / finalDailyRec),
        message: warningMessage, 
      );

    } catch (e) {
      return BudgetEntity(totalMonthlyLimit: 0, totalMonthlySpent: 0, dailyLimit: 0, spentToday: 0, dailyRecommendation: 0, progressPercentage: 0, message: "");
    }
  }

  // ==============================================================================
  // 2. SUBSCRIPTIONS
  // ==============================================================================
  @override
  Future<List<SubscriptionEntity>> getSubscriptions() async {
    try {
      final snapshot = await _firestore
          .collection('transaction')
          .where('userId', isEqualTo: _userId)
          .where('isFixed', isEqualTo: true)
          .get();

      List<SubscriptionEntity> subs = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final String icon = (data['icon'] ?? '').toString().toLowerCase();

        if (icon != 'income' && icon != 'cash_flow') {
          subs.add(SubscriptionEntity(
            id: doc.id,
            name: data['title'] ?? 'Unknown',
            amount: _safeDouble(data['amount']),
            renewalDate: (data['timestamp'] as Timestamp).toDate(), 
            icon: icon,
          ));
        }
      }
      return subs;
    } catch (e) {
      return [];
    }
  }

  // ==============================================================================
  // 3. FINANCIAL GOALS
  // ==============================================================================
  @override
  Future<List<FinancialGoalEntity>> getFinancialGoals() async {
    final querySnapshot = await _firestore.collection('users').doc(_userId).collection('financial_goals').get();
    return querySnapshot.docs.map((doc) => FinancialGoalEntity.fromMap(doc.data(), doc.id)).toList();
  }

  @override
  Future<void> addFinancialGoal(FinancialGoalEntity goal) async {
    await _firestore.collection('users').doc(_userId).collection('financial_goals').add(goal.toMap());
  }

  Future<void> setMainGoal(String goalId) async {
    final ref = _firestore.collection('users').doc(_userId).collection('financial_goals');
    final snapshot = await ref.get();
    final batch = _firestore.batch();
    for (var doc in snapshot.docs) {
      if (doc.id == goalId) {
        batch.update(doc.reference, {'isMainGoal': true});
      } else if (doc.data()['isMainGoal'] == true) {
        batch.update(doc.reference, {'isMainGoal': false});
      }
    }
    await batch.commit();
  }

  Future<void> deleteGoal(String id) async {
    await _firestore.collection('users').doc(_userId).collection('financial_goals').doc(id).delete();
  }

  Future<void> transferBetweenGoals(String fromGoalId, String toGoalId, double amount) async {
    final ref = _firestore.collection('users').doc(_userId).collection('financial_goals');
    
    await _firestore.runTransaction((transaction) async {
      final fromDoc = await transaction.get(ref.doc(fromGoalId));
      final toDoc = await transaction.get(ref.doc(toGoalId));

      if (!fromDoc.exists || !toDoc.exists) throw Exception("Goal not found");

      double fromSaved = _safeDouble(fromDoc.data()!['currentSaved']);
      double toSaved = _safeDouble(toDoc.data()!['currentSaved']);

      if (fromSaved < amount) throw Exception("Insufficient funds in source goal");

      transaction.update(ref.doc(fromGoalId), {'currentSaved': fromSaved - amount});
      transaction.update(ref.doc(toGoalId), {'currentSaved': toSaved + amount});
    });
  }

  Future<void> addIncomeToMainGoal(double amount) async {
    final ref = _firestore.collection('users').doc(_userId).collection('financial_goals');
    final snapshot = await ref.where('isMainGoal', isEqualTo: true).limit(1).get();
    
    if (snapshot.docs.isEmpty) throw Exception("No Main Goal set! Please set a main goal first.");

    final mainGoalDoc = snapshot.docs.first;
    double currentSaved = _safeDouble(mainGoalDoc.data()['currentSaved']);

    await mainGoalDoc.reference.update({'currentSaved': currentSaved + amount});
  }

  // ==============================================================================
  // 4. SMART NOTIFICATIONS (Clean Version - No Local Pop-up)
  // ==============================================================================
  
  /// Call immediately after adding a new transaction
  Future<void> checkAndTriggerNotifications(double transactionAmount, String icon) async {
    try {
      if (icon == 'income') return;

      final budget = await getBudgetOverview();
      
      final financeId = await _financeAccountId;
      double currentBalance = 0.0;
      if (financeId.isNotEmpty) {
         final accountSnapshot = await _firestore.collection('financial_account').doc(financeId).get();
         currentBalance = _safeDouble(accountSnapshot.data()?['balance']);
      }

      // 1. Budget Overflow
      if (budget.spentToday > budget.dailyRecommendation) {
        final double overAmount = budget.spentToday - budget.dailyRecommendation;
        await _sendNotification(
          title: "⚠️ Daily Budget Exceeded",
          body: "You've exceeded your daily limit by RM ${overAmount.toStringAsFixed(2)}. Try to slow down!",
          type: "warning",
        );
      }

      // 2. Large Transaction (> RM 300)
      double largeThreshold = 300.0; 
      if (transactionAmount.abs() > largeThreshold) {
        await _sendNotification(
          title: "🛑 Unusual Transaction",
          body: "A large expense of RM ${transactionAmount.abs().toStringAsFixed(2)} was detected.",
          type: "alert",
        );
      }

      // 3. Low Balance (< RM 100)
      if (currentBalance < 100.0 && currentBalance > 0) {
        await _sendNotification(
          title: "💸 Low Balance Alert",
          body: "Your account balance is low (RM ${currentBalance.toStringAsFixed(2)}).",
          type: "info",
        );
      }
    } catch (e) {
      // debugPrint("Notification Error: $e");
    }
  }

  Future<void> _sendNotification({required String title, required String body, required String type}) async {
    // ✅ WRITES TO 'alerts' COLLECTION (Visible on Alerts Page)
    await _firestore.collection('alerts').add({
      'elderlyUserId': _userId,
      'trustedUserIds': [_userId], 
      'title': title,
      'message': body, // Mapped 'body' to 'message' for compatibility
      'createdAt': FieldValue.serverTimestamp(), // Mapped 'timestamp' to 'createdAt'
      'isRead': false,
      'type': type,
    });
  }
}