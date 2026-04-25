import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../state/user_bloc.dart';
import '../state/user_event.dart';
import '../state/user_state.dart';
import '../../domain/entities/user.dart';
import 'edit_user_page.dart';

class UserProfilePage extends StatefulWidget {
  final String userId;

  const UserProfilePage({super.key, required this.userId});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  @override
  void initState() {
    super.initState();

    // ✅ Load user profile ONCE
    context.read<UserBloc>().add(LoadUserProfile(widget.userId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Profile')),
      body: BlocBuilder<UserBloc, UserState>(
        builder: (context, state) {
          // =========================
          // LOADING
          // =========================
          if (state is UserLoading || state is UserInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          // =========================
          // ERROR
          // =========================
          if (state is UserError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 12),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<UserBloc>().add(
                        LoadUserProfile(widget.userId),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // =========================
          // LOADED / SAVED
          // =========================
          if (state is UserLoaded || state is UserSaveSuccess) {
            final User user = state is UserLoaded
                ? state.user
                : (state as UserSaveSuccess).user;

            final roleLabel = user.isTrusted ? "Trusted User" : "Primary User";

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProfileItem('Name', user.name, Icons.person),
                          const SizedBox(height: 12),
                          _buildProfileItem('Email', user.email, Icons.email),
                          const SizedBox(height: 12),
                          _buildProfileItem('Phone', user.phone, Icons.phone),
                          const SizedBox(height: 12),
                          _buildProfileItem(
                            'Age',
                            user.age.toString(),
                            Icons.cake,
                          ),
                          const SizedBox(height: 12),
                          _buildProfileItem(
                            'Role',
                            roleLabel,
                            Icons.badge,
                            isEmphasis: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditUserPage(user: user),
                        ),
                      );

                      if (context.mounted && result == true) {
                        context.read<UserBloc>().add(
                          LoadUserProfile(user.userId),
                        );
                      }
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit Profile'),
                  ),
                ],
              ),
            );
          }

          return const Center(child: Text('Unexpected state'));
        },
      ),
    );
  }

  // =========================
  // PROFILE ITEM WIDGET
  // =========================
  Widget _buildProfileItem(
    String label,
    String value,
    IconData icon, {
    bool isEmphasis = false,
  }) {
    return Container(
      decoration: isEmphasis
          ? BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            )
          : null,
      padding: isEmphasis ? const EdgeInsets.all(12) : EdgeInsets.zero,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: isEmphasis ? Colors.blue.shade700 : Colors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: isEmphasis ? Colors.blue.shade700 : Colors.grey,
                    fontWeight: isEmphasis
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: isEmphasis ? 18 : 16,
                    fontWeight: isEmphasis ? FontWeight.w700 : FontWeight.w600,
                    color: isEmphasis ? Colors.blue.shade700 : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
