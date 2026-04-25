import 'package:equatable/equatable.dart';
import '../../../domain/entities/recommendation.dart';

// =======================================================
// BASE STATE
// =======================================================
abstract class RecommendationState extends Equatable {
  const RecommendationState();

  @override
  List<Object?> get props => [];
}

class RecommendationInitial extends RecommendationState {}

class RecommendationLoading extends RecommendationState {}

class RecommendationSubmitted extends RecommendationState {}

class RecommendationApproved extends RecommendationState {
  final double appliedLimit;

  const RecommendationApproved(this.appliedLimit);

  @override
  List<Object?> get props => [appliedLimit];
}

class RecommendationRejected extends RecommendationState {}

class RecommendationError extends RecommendationState {
  final String message;

  const RecommendationError(this.message);

  @override
  List<Object?> get props => [message];
}

// =======================================================
// OWNER → PENDING RECOMMENDATIONS
// =======================================================
class PendingRecommendationsLoaded extends RecommendationState {
  final List<Recommendation> recommendations;

  const PendingRecommendationsLoaded(this.recommendations);

  @override
  List<Object?> get props => [recommendations];
}

// =======================================================
// TRUSTED USER → VIEW OWN RECOMMENDATIONS (FIXED ✅)
// =======================================================
class RecommendationsForTrustedUserLoaded extends RecommendationState {
  final List<Recommendation> recommendations;

  const RecommendationsForTrustedUserLoaded(this.recommendations);

  @override
  List<Object?> get props => [recommendations];
}
