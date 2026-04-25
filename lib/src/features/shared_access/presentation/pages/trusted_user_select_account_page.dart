import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../bloc/shared_access/shared_access_bloc.dart';
import '../di/shared_access_setup.dart';
import 'trusted_user_dashboard_page.dart';

class TrustedUserSelectAccountPage extends StatefulWidget {
  const TrustedUserSelectAccountPage({super.key});

  @override
  State<TrustedUserSelectAccountPage> createState() =>
      _TrustedUserSelectAccountPageState();
}

class _TrustedUserSelectAccountPageState
    extends State<TrustedUserSelectAccountPage> {
  bool loading = true;

  /// Each item contains:
  /// { id, name, accountId }
  List<Map<String, dynamic>> elderlyUsers = [];

  @override
  void initState() {
    super.initState();
    _loadLinkedAccounts();
  }

  Future<void> _loadLinkedAccounts() async {
    final trustedUserId = FirebaseAuth.instance.currentUser!.uid;
    final repository = context.read<SharedAccessBloc>().repository;

    final elderlyIds = await repository.getLinkedElderlyUsers(trustedUserId);

    if (elderlyIds.isEmpty) {
      setState(() => loading = false);
      return;
    }

    final results = <Map<String, dynamic>>[];

    for (final id in elderlyIds) {
      final data = await repository.getUserData(id);

      results.add({
        "id": id,
        "name": data["name"] ?? "Unknown",
        "accountId": data["financeAccountId"] ?? "",
      });
    }

    setState(() {
      elderlyUsers = results;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final trustedUserId = FirebaseAuth.instance.currentUser!.uid;
    final sharedAccessSetup = context.read<SharedAccessSetup>();

    return Scaffold(
      appBar: AppBar(title: const Text("Select Account")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : elderlyUsers.isEmpty
          ? const _EmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: elderlyUsers.length,
              itemBuilder: (_, index) {
                final user = elderlyUsers[index];

                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(user["name"]),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // ===================================================
                      // 🔔 ATTACH TRUSTED USER OBSERVER (ONCE)
                      // ===================================================
                      sharedAccessSetup.attachTrustedUser(
                        userId: trustedUserId,
                        name:
                            FirebaseAuth.instance.currentUser?.displayName ??
                            "Trusted User",
                      );

                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TrustedUserDashboardPage(
                            elderlyUserId: user["id"],
                            linkedUserName: user["name"],
                            accountId: user["accountId"],
                            trustedUserId: trustedUserId, // ✅ FIXED
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.link_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            "No linked accounts found",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Back"),
          ),
        ],
      ),
    );
  }
}
