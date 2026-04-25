import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/shared_access/shared_access_bloc.dart';
import '../../presentation/bloc/recommendation/recommendation_bloc.dart';
import 'generate_code_page.dart';
import 'trusted_users_page.dart';
import 'pending_recommendations_page.dart';

class SharedAccessDashboardPage extends StatelessWidget {
  final String elderlyUserId;

  const SharedAccessDashboardPage({super.key, required this.elderlyUserId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Shared Access")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Shared Access",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 24),

            // =============================
            // ADD TRUSTED USER
            // =============================
            _DashboardTile(
              icon: Icons.person_add_alt_1,
              title: "Add Trusted User",
              subtitle: "Generate invitation code",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      // ✅ reuse SAME SharedAccessBloc
                      value: context.read<SharedAccessBloc>(),
                      child: GenerateCodePage(elderlyUserId: elderlyUserId),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // =============================
            // MANAGE TRUSTED USERS
            // =============================
            _DashboardTile(
              icon: Icons.manage_accounts,
              title: "Manage Trusted Users",
              subtitle: "View or remove trusted users",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: context.read<SharedAccessBloc>(),
                      child: TrustedUsersPage(elderlyUserId: elderlyUserId),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // =============================
            // APPROVE BUDGET RECOMMENDATION ✅ FIXED
            // =============================
            _DashboardTile(
              icon: Icons.check_circle_outline,
              title: "Approve Budget Recommendation",
              subtitle: "Review trusted user's suggestions",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      // 🔥 IMPORTANT: reuse SAME RecommendationBloc
                      value: context.read<RecommendationBloc>(),
                      child: PendingRecommendationsPage(
                        elderlyUserId: elderlyUserId,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// =======================================================
// PRIVATE DASHBOARD TILE WIDGET
// =======================================================
class _DashboardTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DashboardTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 36),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
