import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../../domain/repositories/shared_access_repository.dart';
import 'trusted_user_dashboard_page.dart';

class LinkSuccessPage extends StatelessWidget {
  final String elderlyUserId;
  final String linkedUserName;
  final int? age;
  final String? relationship;

  const LinkSuccessPage({
    super.key,
    required this.elderlyUserId,
    required this.linkedUserName,
    this.age,
    this.relationship,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Link Successful"),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 32),

              // =========================
              // SUCCESS ICON (RESTORED)
              // =========================
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 64,
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                "Successfully Linked!",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              const Text(
                "You are now connected to the following account",
                style: TextStyle(fontSize: 15, color: Colors.grey),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              // =========================
              // INFO CARD (RESTORED)
              // =========================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _InfoRow(label: "Name", value: linkedUserName),
                    const Divider(),
                    _InfoRow(label: "Age", value: age?.toString() ?? "-"),
                    const Divider(),
                    _InfoRow(
                      label: "Relationship",
                      value: relationship ?? "Not specified",
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // =========================
              // PROCEED BUTTON
              // =========================
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("User not authenticated")),
                      );
                      return;
                    }

                    final SharedAccessRepository repo = context
                        .read<SharedAccessRepository>();

                    // 🔍 Fetch elderly user data
                    final elderlyData = await repo.getUserData(elderlyUserId);

                    final String? accountId =
                        elderlyData['financeAccountId'] as String?;

                    if (accountId == null || accountId.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Financial account not found for user"),
                        ),
                      );
                      return;
                    }

                    if (!context.mounted) return;

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TrustedUserDashboardPage(
                          elderlyUserId: elderlyUserId,
                          linkedUserName:
                              elderlyData['name']?.toString() ?? "Unknown",
                          trustedUserId: user.uid,
                          accountId: accountId,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    "Proceed to Dashboard",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =======================================================
// INFO ROW (RESTORED)
// =======================================================
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
