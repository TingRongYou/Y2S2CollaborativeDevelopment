import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../presentation/bloc/recommendation/recommendation_bloc.dart';
import '../../presentation/bloc/recommendation/recommendation_event.dart';
import '../../presentation/bloc/recommendation/recommendation_state.dart';
import '../../domain/entities/recommendation.dart';

class PendingRecommendationsPage extends StatefulWidget {
  final String elderlyUserId;

  const PendingRecommendationsPage({super.key, required this.elderlyUserId});

  @override
  State<PendingRecommendationsPage> createState() =>
      _PendingRecommendationsPageState();
}

class _PendingRecommendationsPageState
    extends State<PendingRecommendationsPage> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    context.read<RecommendationBloc>().add(
      LoadPendingRecommendations(elderlyUserId: widget.elderlyUserId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Budget Recommendations"),
        centerTitle: true,
      ),
      body: BlocConsumer<RecommendationBloc, RecommendationState>(
        listener: (context, state) {
          if (state is RecommendationApproved) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "Daily limit updated to RM ${state.appliedLimit.toStringAsFixed(2)}",
                ),
              ),
            );
            _load();
          }

          if (state is RecommendationRejected) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Recommendation rejected")),
            );
            _load();
          }
        },
        builder: (context, state) {
          if (state is RecommendationLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is RecommendationError) {
            return Center(
              child: Text(
                state.message,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (state is PendingRecommendationsLoaded) {
            if (state.recommendations.isEmpty) {
              return const _EmptyState();
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: state.recommendations.length,
              itemBuilder: (_, index) {
                final rec = state.recommendations[index];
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
// RECOMMENDATION CARD
// =======================================================
class _RecommendationCard extends StatelessWidget {
  final Recommendation recommendation;

  const _RecommendationCard({required this.recommendation});

  @override
  Widget build(BuildContext context) {
    final bool isLoading =
        context.watch<RecommendationBloc>().state is RecommendationLoading;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
              SizedBox(width: 10),
              Text(
                "You have a pending recommendation",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            "Recommendation Details",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          _detailRow(
            "Recommended By",
            recommendation.recommendedBy["name"] ?? "Trusted User",
          ),
          _detailRow(
            "Suggested Amount",
            "RM ${recommendation.amount.toStringAsFixed(2)}",
            highlight: true,
          ),
          const SizedBox(height: 10),
          _detailRow(
            "Reason",
            recommendation.note?.isNotEmpty == true
                ? recommendation.note!
                : "-",
          ),
          const Divider(height: 36),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          context.read<RecommendationBloc>().add(
                            ApproveRecommendation(
                              recommendationId: recommendation.id,
                              elderlyUserId:
                                  recommendation.elderlyUserId, // ✅ FIX
                              accountId: recommendation.accountId,
                              appliedLimit: recommendation.amount,
                            ),
                          );
                        },
                  child: const Text("Approve"),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          context.read<RecommendationBloc>().add(
                            RejectRecommendation(
                              recommendationId: recommendation.id,
                            ),
                          );
                        },
                  child: const Text("Reject"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 140, child: Text(label)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

// =======================================================
// EMPTY STATE
// =======================================================
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text("No pending recommendations"));
  }
}
