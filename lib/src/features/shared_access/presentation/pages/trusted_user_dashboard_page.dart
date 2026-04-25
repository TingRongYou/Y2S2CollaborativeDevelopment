import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'spending_summary_page.dart';
import 'alerts_page.dart';
import 'recommend_budget_page.dart';
import 'recommendation_status_page.dart';
import '../../domain/services/alert_service.dart';
import '../bloc/recommendation/recommendation_bloc.dart';
import '../../domain/observer/trusted_user_observer_impl.dart';

class TrustedUserDashboardPage extends StatefulWidget {
  final String elderlyUserId;
  final String linkedUserName;
  final String accountId;
  final String trustedUserId;

  const TrustedUserDashboardPage({
    super.key,
    required this.elderlyUserId,
    required this.linkedUserName,
    required this.accountId,
    required this.trustedUserId,
  });

  @override
  State<TrustedUserDashboardPage> createState() =>
      _TrustedUserDashboardPageState();
}

class _TrustedUserDashboardPageState extends State<TrustedUserDashboardPage> {
  TrustedUserObserverImpl? _observer;
  bool _attached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_attached) {
      _observer = TrustedUserObserverImpl(
        userId: widget.trustedUserId,
        name: widget.linkedUserName,
      );

      // ✅ FIX: attach observer via AlertService
      context.read<AlertService>().attachObserver(_observer!);
      _attached = true;
    }
  }

  @override
  void dispose() {
    if (_observer != null) {
      // ✅ FIX: detach observer via AlertService
      context.read<AlertService>().detachObserver(widget.trustedUserId);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trusted User Dashboard")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Linked User",
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 4),
              Text(
                widget.linkedUserName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 32),

              _ActionCard(
                icon: Icons.receipt_long,
                title: "View Spending Summary",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SpendingSummaryPage(
                        elderlyUserId: widget.elderlyUserId,
                        isReadOnly: true,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              _ActionCard(
                icon: Icons.warning_amber_rounded,
                title: "View Alerts",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AlertsPage(trustedUserId: widget.trustedUserId),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              _ActionCard(
                icon: Icons.thumb_up_alt_outlined,
                title: "Recommend Daily Budget",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: context.read<RecommendationBloc>(),
                        child: RecommendBudgetPage(
                          elderlyUserId: widget.elderlyUserId,
                          accountId: widget.accountId,
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              _ActionCard(
                icon: Icons.fact_check_outlined,
                title: "View Recommendation Status",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecommendationStatusPage(
                        trustedUserId: widget.trustedUserId,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =======================================================
// ACTION CARD
// =======================================================
class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
