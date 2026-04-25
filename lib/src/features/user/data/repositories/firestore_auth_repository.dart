// lib/src/features/user/data/repositories/firestore_auth_repository.dart

import '../../domain/entities/user.dart';
import '../../domain/factories/user_factory.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../datasources/user_remote_datasource.dart';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseAuthRepository implements AuthRepository {
  final AuthRemoteDataSource _auth;
  final UserRemoteDataSource _userRemote;
  final UserFactory _factory;

  FirebaseAuthRepository({
    required fb.FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
    required UserFactory factory,
    String usersCollection = 'Users',
  }) : _auth = AuthRemoteDataSource(firebaseAuth),
       _userRemote = UserRemoteDataSource(
         firestore,
         collectionName: usersCollection,
       ),
       _factory = factory;

  // ----------------------------------------------------
  // SIGN IN
  // ----------------------------------------------------
  @override
  Future<User> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user?.uid;
    if (uid == null) {
      throw Exception("Failed: Firebase user has no uid");
    }

    final data = await _userRemote.getUserById(uid);
    if (data == null) {
      throw Exception("User profile missing in Firestore");
    }

    return _factory.createUser(data);
  }

  // ----------------------------------------------------
  // SIGN UP — FINAL & CORRECT
  // ----------------------------------------------------
  @override
  Future<User> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String phone,
    required int age,
    required String password,
    required bool isTrustedUser,
  }) async {
    // 1️⃣ Create Firebase Auth account
    final credential = await _auth.signUpWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user?.uid;
    if (uid == null) {
      throw Exception("Sign up failed: No UID returned.");
    }

    // ✅ Finance account ID = UID
    final financeAccountId = uid;

    // 2️⃣ Prepare USER document
    final Map<String, dynamic> data = {
      'userId': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'age': age,

      // 🔑 Role
      'isTrustedUser': isTrustedUser,

      // 💳 Finance
      'financeAccountId': financeAccountId,

      // 🛡️ Optional safety fields
      'riskLevel': null,
      'spendingLimit': null,
      'healthFlags': null,
    };

    // 3️⃣ Save USER document
    await _userRemote.createUser(uid, data);

    // 4️⃣ Create Financial Account
    await FirebaseFirestore.instance
        .collection("financial_account")
        .doc(financeAccountId)
        .set({
          "balance": 0.0,
          "cardTier": "FinGuard Basic",
          "cardNumber": "0000",
          "transactionLimit": 2000.0,
          "notificationsEnabled": true,
          "createdAt": Timestamp.now(),
        });

    // 5️⃣ Return domain model
    return _factory.createUser(data);
  }

  // ----------------------------------------------------
  // PASSWORD RESET
  // ----------------------------------------------------
  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email);
  }

  // ----------------------------------------------------
  // CHANGE PASSWORD
  // ----------------------------------------------------
  @override
  Future<void> changePassword(String newPassword) {
    return _auth.changePassword(newPassword);
  }

  // ----------------------------------------------------
  // SIGN OUT
  // ----------------------------------------------------
  @override
  Future<void> signOut() {
    return _auth.signOut();
  }

  // ----------------------------------------------------
  // CURRENT USER
  // ----------------------------------------------------
  @override
  Future<User?> getCurrentUser() async {
    final fbUser = _auth.currentUser;
    if (fbUser == null) return null;

    final data = await _userRemote.getUserById(fbUser.uid);
    if (data == null) return null;

    return _factory.createUser(data);
  }
}
