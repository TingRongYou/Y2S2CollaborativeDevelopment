import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../profile/widgets/profile_avatar.dart';
import '../widgets/primary_button.dart';

import '../state/user_bloc.dart';
import '../state/user_state.dart';
import '../state/user_event.dart';
import '/src/routes/app_routes.dart';

import 'edit_user_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    context.read<UserBloc>().add(LoadCurrentUser());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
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
      body: BlocBuilder<UserBloc, UserState>(
        builder: (context, state) {
          if (state is UserLoading || state is UserInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is UserError) {
            return Center(child: Text("Error: ${state.message}"));
          }

          if (state is! UserLoaded && state is! UserSaveSuccess) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = state is UserLoaded
              ? state.user
              : (state as UserSaveSuccess).user;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              children: [
                const ProfileAvatar(size: 90),
                const SizedBox(height: 12),

                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),

                const SizedBox(height: 20),

                PrimaryButton(
                  text: "Edit Profile",
                  onPressed: () async {
                    final updated = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditUserPage(user: user),
                      ),
                    );

                    if (updated == true && mounted) {
                      context.read<UserBloc>().add(LoadCurrentUser());
                    }
                  },
                ),

                const SizedBox(height: 30),

                _buildInfoCard(
                  title: "Personal Information",
                  items: [
                    _infoRow(
                      icon: Icons.phone,
                      label: "Phone Number",
                      value: user.phone,
                    ),
                    _infoRow(
                      icon: Icons.cake,
                      label: "Age",
                      value: "${user.age}",
                    ),
                    _infoRow(
                      icon: Icons.verified_user,
                      label: "User Role",
                      value: user.isTrusted ? "TRUSTED USER" : "PRIMARY USER",
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                _buildInfoCard(
                  title: "Account",
                  items: [
                    _settingsTile(
                      icon: Icons.group_outlined,
                      title: "Shared Access",
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.sharedAccessRoleSelection,
                        );
                      },
                    ),

                    _settingsTile(
                      icon: Icons.lock_outline,
                      title: "Change Password",
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.changePassword,
                      ),
                    ),

                    _settingsTile(
                      icon: Icons.logout,
                      title: "Log Out",
                      color: Colors.red,
                      onTap: () {
                        context.read<UserBloc>().add(UserClearRequested());
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRoutes.signIn,
                          (_) => false,
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard({required String title, required List<Widget> items}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...items,
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.deepPurple.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.deepPurple, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = Colors.black87,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(fontSize: 15, color: color)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
