// lib/src/features/user/data/repositories/firestore_user_repository.dart

import '../../domain/entities/user.dart';
import '../../domain/factories/user_factory.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_datasource.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

class FirestoreUserRepository implements UserRepository {
  final UserRemoteDataSource _remote;
  final UserFactory _factory;

  FirestoreUserRepository({
    required FirebaseFirestore firestore,
    required UserFactory factory,
    String collectionName = 'Users',
  }) : _remote = UserRemoteDataSource(
         firestore,
         collectionName: collectionName,
       ),
       _factory = factory;

  // ----------------------------------------------------
  // GET USER BY ID
  // ----------------------------------------------------
  @override
  Future<User> getUserById(String userId) async {
    final map = await _remote.getUserById(userId);
    if (map == null) {
      throw Exception("User not found: $userId");
    }
    return _factory.createUser(map);
  }

  // ----------------------------------------------------
  // CREATE USER
  // ----------------------------------------------------
  @override
  Future<void> createUser(User user) async {
    return _remote.createUser(user.userId, _toJson(user));
  }

  // ----------------------------------------------------
  // UPDATE USER
  // ----------------------------------------------------
  @override
  Future<void> updateUser(User user) async {
    return _remote.updateUser(user.userId, _toJson(user));
  }

  // ----------------------------------------------------
  // DELETE USER
  // ----------------------------------------------------
  @override
  Future<void> deleteUser(String userId) {
    return _remote.deleteUser(userId);
  }

  // ----------------------------------------------------
  // GET CURRENT USER
  // ----------------------------------------------------
  @override
  Future<User?> getCurrentUser() async {
    final firebaseUser = fb.FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return null;

    final map = await _remote.getUserById(firebaseUser.uid);
    if (map == null) return null;

    return _factory.createUser(map);
  }

  // ----------------------------------------------------
  // MAP USER → FIRESTORE JSON
  // ----------------------------------------------------
  Map<String, dynamic> _toJson(User user) {
    return {
      'userId': user.userId,
      'name': user.name,
      'email': user.email,
      'phone': user.phone,
      'age': user.age,

      // 🔑 Role
      'isTrustedUser': user.isTrustedUser,

      // 💳 Finance
      'financeAccountId': user.financeAccountId,

      // 🛡️ Optional fields
      'riskLevel': user.riskLevel,
      'spendingLimit': user.spendingLimit,
      'healthFlags': user.healthFlags,
    };
  }
}
