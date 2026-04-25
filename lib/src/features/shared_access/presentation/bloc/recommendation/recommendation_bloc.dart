import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../domain/entities/recommendation.dart';
import 'recommendation_event.dart';
import 'recommendation_state.dart';

class RecommendationBloc
    extends Bloc<RecommendationEvent, RecommendationState> {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  RecommendationBloc({required this.firestore, required this.auth})
    : super(RecommendationInitial()) {
    on<SubmitRecommendation>(_onSubmit);
    on<LoadPendingRecommendations>(_onLoadPending);
    on<ApproveRecommendation>(_onApprove);
    on<RejectRecommendation>(_onReject);

    // 🔥 Trusted User → Load own recommendations
    on<LoadRecommendationsForTrustedUser>(_onLoadForTrustedUser);
  }

  // =======================================================
  // TRUSTED USER → SUBMIT RECOMMENDATION
  // =======================================================
  Future<void> _onSubmit(
    SubmitRecommendation event,
    Emitter<RecommendationState> emit,
  ) async {
    emit(RecommendationLoading());

    try {
      final user = auth.currentUser!;
      final docRef = firestore.collection('budget_recommendations').doc();

      await docRef.set({
        "elderlyUserId": event.elderlyUserId,
        "accountId": event.accountId,
        "recommendedBy": {"userId": user.uid, "name": event.recommendedByName},
        "amount": event.amount,
        "note": event.note,
        "status": "pending",
        "createdAt": FieldValue.serverTimestamp(),
        "reviewedAt": null,
        "reviewedBy": null,
        "appliedLimit": null,
      });

      emit(RecommendationSubmitted());
    } catch (e) {
      emit(RecommendationError(e.toString()));
    }
  }

  // =======================================================
  // TRUSTED USER → LOAD OWN RECOMMENDATIONS
  // =======================================================
  Future<void> _onLoadForTrustedUser(
    LoadRecommendationsForTrustedUser event,
    Emitter<RecommendationState> emit,
  ) async {
    emit(RecommendationLoading());

    try {
      final snapshot = await firestore
          .collection('budget_recommendations')
          .where('recommendedBy.userId', isEqualTo: event.trustedUserId)
          .orderBy('createdAt', descending: true)
          .get();

      final recommendations = snapshot.docs
          .map((doc) => Recommendation.fromDoc(doc))
          .toList();

      emit(RecommendationsForTrustedUserLoaded(recommendations));
    } catch (e) {
      emit(RecommendationError(e.toString()));
    }
  }

  // =======================================================
  // OWNER → LOAD PENDING RECOMMENDATIONS (FIXED ✅)
  // =======================================================
  Future<void> _onLoadPending(
    LoadPendingRecommendations event,
    Emitter<RecommendationState> emit,
  ) async {
    emit(RecommendationLoading());

    try {
      final snapshot = await firestore
          .collection('budget_recommendations')
          .where('elderlyUserId', isEqualTo: event.elderlyUserId)
          .where('status', isEqualTo: 'pending')
          .orderBy('createdAt', descending: true)
          .get();

      final recommendations = snapshot.docs
          .map((doc) => Recommendation.fromDoc(doc))
          .toList();

      emit(PendingRecommendationsLoaded(recommendations));
    } catch (e) {
      emit(RecommendationError(e.toString()));
    }
  }

  // =======================================================
  // OWNER → APPROVE RECOMMENDATION
  // =======================================================
  Future<void> _onApprove(
    ApproveRecommendation event,
    Emitter<RecommendationState> emit,
  ) async {
    emit(RecommendationLoading());

    try {
      final owner = auth.currentUser!;

      // 1️⃣ Update financial account (optional, keep if needed)
      await firestore
          .collection('financial_account')
          .doc(event.accountId)
          .update({"transactionLimit": event.appliedLimit});

      // 2️⃣ 🔥 UPDATE ELDERLY USER SPENDING LIMIT (CRITICAL FIX)
      await firestore
          .collection('Users')
          .doc(event.elderlyUserId) // ✅ NOT owner.uid
          .set({"spendingLimit": event.appliedLimit}, SetOptions(merge: true));

      // 3️⃣ Update recommendation status
      await firestore
          .collection('budget_recommendations')
          .doc(event.recommendationId)
          .update({
            "status": "approved",
            "reviewedAt": FieldValue.serverTimestamp(),
            "reviewedBy": {
              "userId": owner.uid,
              "name": owner.displayName ?? "Account Owner",
            },
            "appliedLimit": event.appliedLimit,
          });

      emit(RecommendationApproved(event.appliedLimit));
    } catch (e) {
      emit(RecommendationError(e.toString()));
    }
  }

  // =======================================================
  // OWNER → REJECT RECOMMENDATION
  // =======================================================
  Future<void> _onReject(
    RejectRecommendation event,
    Emitter<RecommendationState> emit,
  ) async {
    emit(RecommendationLoading());

    try {
      final owner = auth.currentUser!;

      await firestore
          .collection('budget_recommendations')
          .doc(event.recommendationId)
          .update({
            "status": "rejected",
            "reviewedAt": FieldValue.serverTimestamp(),
            "reviewedBy": {
              "userId": owner.uid,
              "name": owner.displayName ?? "Account Owner",
            },
          });

      emit(RecommendationRejected());
    } catch (e) {
      emit(RecommendationError(e.toString()));
    }
  }
}
