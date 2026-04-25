import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/recommendation/recommendation_bloc.dart';
import '../bloc/recommendation/recommendation_event.dart'; // ✅ FIX
import '../bloc/recommendation/recommendation_state.dart';
import '../../domain/entities/recommendation.dart';

class RecommendationStatusPage extends StatefulWidget {
  final String trustedUserId;

  const RecommendationStatusPage({super.key, required this.trustedUserId});

  @override
  State<RecommendationStatusPage> createState() =>
      _RecommendationStatusPageState();
}

class _RecommendationStatusPageState extends State<RecommendationStatusPage> {
  @override
  void initState() {
    super.initState();

    // 🔥 Load recommendations submitted by this trusted user
    context.read<RecommendationBloc>().add(
      LoadRecommendationsForTrustedUser(trustedUserId: widget.trustedUserId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Recommendation Status")),
      body: BlocBuilder<RecommendationBloc, RecommendationState>(
        builder: (context, state) {
          if (state is RecommendationLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is RecommendationError) {
            return Center(child: Text(state.message));
          }

          // ✅ FIXED: correct state
          if (state is RecommendationsForTrustedUserLoaded) {
            if (state.recommendations.isEmpty) {
              return const Center(
                child: Text("No recommendations submitted yet."),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.recommendations.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final Recommendation rec = state.recommendations[index];

                return _RecommendationCard(recommendation: rec);
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

// =======================================================
// RECOMMENDATION CARD (VIEW-ONLY)
// =======================================================

class _RecommendationCard extends StatelessWidget {
  final Recommendation recommendation;

  const _RecommendationCard({required this.recommendation});

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'approved':
        return "Approved";
      case 'rejected':
        return "Rejected";
      default:
        return "Pending";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ================= STATUS =================
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Recommended Amount",
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
              Chip(
                label: Text(
                  _statusLabel(recommendation.status),
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: _statusColor(recommendation.status),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            "RM ${recommendation.amount.toStringAsFixed(2)}",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          if (recommendation.note != null &&
              recommendation.note!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              "Note: ${recommendation.note}",
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
          ],

          const SizedBox(height: 12),

          // ================= REVIEW INFO =================
          if (recommendation.reviewedAt != null)
            Text(
              "Reviewed on: ${recommendation.reviewedAt!.toDate()}",
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            )
          else
            Text(
              "Awaiting review",
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
        ],
      ),
    );
  }
}
