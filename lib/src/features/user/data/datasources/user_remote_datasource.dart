import 'package:cloud_firestore/cloud_firestore.dart';

class UserRemoteDataSource {
  final CollectionReference<Map<String, dynamic>> _collection;

  UserRemoteDataSource(
    FirebaseFirestore firestore, {
    required String collectionName,
  }) : _collection = firestore.collection(collectionName);

  Future<Map<String, dynamic>?> getUserById(String userId) async {
    final doc = await _collection.doc(userId).get();
    return doc.data();
  }

  Future<void> createUser(String userId, Map<String, dynamic> data) {
    return _collection.doc(userId).set(data);
  }

  Future<void> updateUser(String userId, Map<String, dynamic> data) {
    return _collection.doc(userId).update(data);
  }

  Future<void> deleteUser(String userId) {
    return _collection.doc(userId).delete();
  }
}
