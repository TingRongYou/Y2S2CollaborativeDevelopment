import 'package:equatable/equatable.dart';

/// =======================================================
/// BASE EVENT
/// =======================================================
abstract class RecommendationEvent extends Equatable {
  const RecommendationEvent();

  @override
  List<Object?> get props => [];
}

/// =======================================================
/// TRUSTED USER → SUBMIT RECOMMENDATION
/// =======================================================
class SubmitRecommendation extends RecommendationEvent {
  final String elderlyUserId;
  final String accountId;
  final double amount;
  final String note;
  final String recommendedByName;

  const SubmitRecommendation({
    required this.elderlyUserId,
    required this.accountId,
    required this.amount,
    required this.note,
    required this.recommendedByName,
  });

  @override
  List<Object?> get props => [
    elderlyUserId,
    accountId,
    amount,
    note,
    recommendedByName,
  ];
}

/// =======================================================
/// TRUSTED USER → LOAD OWN RECOMMENDATIONS
/// (View Pending / Approved / Rejected)
/// =======================================================
class LoadRecommendationsForTrustedUser extends RecommendationEvent {
  final String trustedUserId;

  const LoadRecommendationsForTrustedUser({required this.trustedUserId});

  @override
  List<Object?> get props => [trustedUserId];
}

/// =======================================================
/// OWNER → LOAD PENDING RECOMMENDATIONS
/// =======================================================
class LoadPendingRecommendations extends RecommendationEvent {
  final String elderlyUserId;

  const LoadPendingRecommendations({required this.elderlyUserId});

  @override
  List<Object?> get props => [elderlyUserId];
}

/// =======================================================
/// OWNER → APPROVE RECOMMENDATION (🔥 FIXED)
/// =======================================================
class ApproveRecommendation extends RecommendationEvent {
  final String recommendationId;
  final String elderlyUserId; // 🔥 REQUIRED
  final String accountId;
  final double appliedLimit;

  const ApproveRecommendation({
    required this.recommendationId,
    required this.elderlyUserId,
    required this.accountId,
    required this.appliedLimit,
  });

  @override
  List<Object?> get props => [
    recommendationId,
    elderlyUserId,
    accountId,
    appliedLimit,
  ];
}

/// =======================================================
/// OWNER → REJECT RECOMMENDATION
/// =======================================================
class RejectRecommendation extends RecommendationEvent {
  final String recommendationId;

  const RejectRecommendation({required this.recommendationId});

  @override
  List<Object?> get props => [recommendationId];
}
