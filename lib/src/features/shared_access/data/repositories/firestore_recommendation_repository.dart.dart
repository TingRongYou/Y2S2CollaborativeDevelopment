import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/recommendation.dart';
import '../../domain/repositories/recommendation_repository.dart';

class FirestoreRecommendationRepository implements RecommendationRepository {
  final FirebaseFirestore firestore;

  FirestoreRecommendationRepository({required this.firestore});

  static const String _collection = 'budget_recommendations';

  // =======================================================
  // CREATE RECOMMENDATION (TRUSTED USER)
  // =======================================================
  @override
  Future<void> createRecommendation(Recommendation recommendation) async {
    await firestore.collection(_collection).add({
      ...recommendation.toMap(),
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'reviewedAt': null,
      'reviewedBy': null,
      'appliedLimit': null,
    });
  }

  // =======================================================
  // WATCH PENDING RECOMMENDATIONS (ACCOUNT OWNER)
  // =======================================================
  @override
  Stream<List<Recommendation>> watchPendingRecommendations(
    String elderlyUserId,
  ) {
    return firestore
        .collection(_collection)
        .where('elderlyUserId', isEqualTo: elderlyUserId)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Recommendation.fromDoc(doc)).toList(),
        );
  }

  // =======================================================
  // APPROVE / REJECT RECOMMENDATION (ACCOUNT OWNER)
  // =======================================================
  @override
  Future<void> reviewRecommendation({
    required String recommendationId,
    required String status, // approved | rejected
    required Map<String, dynamic> reviewedBy,
    double? appliedLimit,
  }) async {
    final Map<String, dynamic> updateData = {
      'status': status,
      'reviewedBy': reviewedBy,
      'reviewedAt': FieldValue.serverTimestamp(),
    };

    // 🔥 Only save appliedLimit when approved
    if (status == 'approved' && appliedLimit != null) {
      updateData['appliedLimit'] = appliedLimit;
    }

    await firestore
        .collection(_collection)
        .doc(recommendationId)
        .update(updateData);
  }
}
