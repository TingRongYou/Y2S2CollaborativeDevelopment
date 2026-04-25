import '../entities/recommendation.dart';

abstract class RecommendationRepository {
  /// Trusted user submits a recommendation
  Future<void> createRecommendation(Recommendation recommendation);

  /// Account owner views pending recommendations
  Stream<List<Recommendation>> watchPendingRecommendations(
    String elderlyUserId,
  );

  /// Account owner approves or rejects recommendation
  Future<void> reviewRecommendation({
    required String recommendationId,
    required String status, // approved | rejected
    required Map<String, dynamic> reviewedBy,
    double? appliedLimit,
  });
}
