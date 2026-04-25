import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, "/home");
            }
          },
        ),
      ),

      // ✅ BODY MUST BE HERE
      body: ListView(
        children: [
          const SizedBox(height: 12),

          // =========================
          // ACCOUNT SECTION
          // =========================
          _sectionHeader("Account"),

          _menuTile(
            context,
            title: "Change Password",
            icon: Icons.lock_outline,
            route: "/change-password",
          ),

          _menuTile(
            context,
            title: "Financial Account",
            icon: Icons.account_balance_wallet_outlined,
            route: "/financial-account",
          ),

          _menuTile(
            context,
            title: "Manage Card",
            icon: Icons.credit_card_outlined,
            route: "/manage-card",
          ),

          _menuTile(
            context,
            title: "Transaction Limit",
            icon: Icons.trending_up_outlined,
            route: "/transaction-limit",
          ),

          const SizedBox(height: 20),

          // =========================
          // PREFERENCES
          // =========================
          _sectionHeader("Preferences"),

          _menuTile(
            context,
            title: "Notification Settings",
            icon: Icons.notifications_outlined,
            route: "/notification-settings",
          ),

          _menuTile(
            context,
            title: "Terms & Conditions",
            icon: Icons.article_outlined,
            route: "/terms",
          ),

          _menuTile(
            context,
            title: "About FinGuard",
            icon: Icons.info_outline,
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: "FinGuard",
                applicationVersion: "1.0.0",
                applicationLegalese:
                    "FinGuard helps elderly users with safety alerts, financial awareness, and trusted access.",
              );
            },
          ),

          const SizedBox(height: 20),

          // =========================
          // SIGN OUT
          // =========================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  "/sign-in",
                  (route) => false,
                );
              },
              child: const Text("Sign Out", style: TextStyle(fontSize: 16)),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // ===========================================================
  // HELPERS
  // ===========================================================

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          color: Colors.deepPurple,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _menuTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    String? route,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.deepPurple),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap ?? () => Navigator.pushNamed(context, route!),
    );
  }
}
