// lib/src/features/shared_access/presentation/pages/trusted_users_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/shared_access/shared_access_bloc.dart';
import '../bloc/shared_access/shared_access_event.dart';
import '../bloc/shared_access/shared_access_state.dart';

import '../widgets/trusted_user_tile.dart';
import '../widgets/remove_trusted_user_dialog.dart';

class TrustedUsersPage extends StatefulWidget {
  final String elderlyUserId; // 👈 owner id (the logged-in primary user)

  const TrustedUsersPage({super.key, required this.elderlyUserId});

  @override
  State<TrustedUsersPage> createState() => _TrustedUsersPageState();
}

class _TrustedUsersPageState extends State<TrustedUsersPage> {
  @override
  void initState() {
    super.initState();

    // ✅ Trigger Firestore load via Bloc
    context.read<SharedAccessBloc>().add(
      LoadTrustedUsers(elderlyUserId: widget.elderlyUserId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Trusted Users")),
      body: BlocConsumer<SharedAccessBloc, SharedAccessState>(
        listener: (context, state) {
          if (state is SharedAccessError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }

          if (state is TrustedUserRemoved) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("${state.userName} removed successfully")),
            );
          }
        },
        builder: (context, state) {
          // ---------------------------
          // LOADING
          // ---------------------------
          if (state is SharedAccessLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // ---------------------------
          // LOADED
          // ---------------------------
          if (state is TrustedUsersLoaded) {
            final users = state.users;

            if (users.isEmpty) {
              return const Center(
                child: Text(
                  "No trusted users linked",
                  style: TextStyle(fontSize: 16),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final user = users[index];

                return TrustedUserTile(
                  name: user.name,
                  phone: user.phone,
                  onRemove: () {
                    showDialog(
                      context: context,
                      builder: (_) => RemoveTrustedUserDialog(
                        userName: user.name,
                        onConfirm: () {
                          // ✅ remove from Firestore (both sides) via Bloc
                          context.read<SharedAccessBloc>().add(
                            RemoveTrustedUserRequested(
                              elderlyUserId: widget.elderlyUserId,
                              trustedUserId: user.userId,
                              userName: user.name,
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            );
          }

          // ---------------------------
          // DEFAULT / INITIAL
          // ---------------------------
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
