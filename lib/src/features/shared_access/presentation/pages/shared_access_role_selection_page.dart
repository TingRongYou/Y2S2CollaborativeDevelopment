import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../bloc/shared_access/shared_access_bloc.dart';

import 'shared_access_dashboard_page.dart';
import 'enter_invitation_code_page.dart';
import 'trusted_user_select_account_page.dart';

class SharedAccessRoleSelectionPage extends StatelessWidget {
  const SharedAccessRoleSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Shared Access")),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 40),

              const Text(
                "How would you like to proceed?",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 32),

              // =========================
              // ACCOUNT OWNER
              // =========================
              _OptionCard(
                icon: Icons.person,
                title: "I am the Account Owner",
                subtitle: "Manage trusted users and approvals",
                onTap: () {
                  final elderlyUserId = FirebaseAuth.instance.currentUser!.uid;

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SharedAccessDashboardPage(
                        elderlyUserId: elderlyUserId,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // =========================
              // TRUSTED USER (LINK CODE)
              // =========================
              _OptionCard(
                icon: Icons.group,
                title: "I am a Trusted User",
                subtitle: "Link using invitation code",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EnterInvitationCodePage(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // =========================
              // TRUSTED USER DASHBOARD
              // =========================
              _OptionCard(
                icon: Icons.dashboard,
                title: "Trusted User Dashboard",
                subtitle: "View linked accounts",
                onTap: () async {
                  final trustedUserId = FirebaseAuth.instance.currentUser!.uid;

                  final repository = context
                      .read<SharedAccessBloc>()
                      .repository;

                  final elderlyIds = await repository.getLinkedElderlyUsers(
                    trustedUserId,
                  );

                  if (elderlyIds.isEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const _NoLinkedAccountPage(),
                      ),
                    );
                    return;
                  }

                  // ✅ ALWAYS GO THROUGH SELECT ACCOUNT PAGE
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TrustedUserSelectAccountPage(),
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
// OPTION CARD (Reusable)
// =======================================================
class _OptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OptionCard({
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
        padding: const EdgeInsets.all(20),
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
                  Text(subtitle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =======================================================
// EMPTY STATE PAGE
// =======================================================
class _NoLinkedAccountPage extends StatelessWidget {
  const _NoLinkedAccountPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trusted User Dashboard")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.link_off, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                "No linked account found",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "Please link to an account using an invitation code.",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Back"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
