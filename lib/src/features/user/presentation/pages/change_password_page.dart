import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final currentPass = TextEditingController();
  final newPass = TextEditingController();
  final confirmPass = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool loading = false;

  // 👁️ VISIBILITY STATES
  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;

  @override
  void dispose() {
    currentPass.dispose();
    newPass.dispose();
    confirmPass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Change Password")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _field(
                label: "Current Password",
                controller: currentPass,
                obscure: !_showCurrent,
                toggle: () {
                  setState(() => _showCurrent = !_showCurrent);
                },
                visible: _showCurrent,
              ),
              const SizedBox(height: 16),

              _field(
                label: "New Password",
                controller: newPass,
                obscure: !_showNew,
                toggle: () {
                  setState(() => _showNew = !_showNew);
                },
                visible: _showNew,
              ),
              const SizedBox(height: 16),

              _field(
                label: "Confirm Password",
                controller: confirmPass,
                obscure: !_showConfirm,
                toggle: () {
                  setState(() => _showConfirm = !_showConfirm);
                },
                visible: _showConfirm,
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: loading ? null : _changePassword,
                child: loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Update Password"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback toggle,
    required bool visible,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: Icon(visible ? Icons.visibility : Icons.visibility_off),
          onPressed: toggle,
        ),
      ),
      validator: (val) {
        if (val == null || val.isEmpty) {
          return "This field is required.";
        }

        // =========================
        // NEW PASSWORD VALIDATION
        // =========================
        if (label == "New Password") {
          if (val == currentPass.text) {
            return "New password must be different from current password.";
          }

          if (val.length < 8) {
            return "Password must be at least 8 characters.";
          }

          final strongRegex = RegExp(r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d).+$');

          if (!strongRegex.hasMatch(val)) {
            return "Password must include uppercase, lowercase, and a number.";
          }
        }

        // =========================
        // CONFIRM PASSWORD
        // =========================
        if (label == "Confirm Password" && val != newPass.text) {
          return "Passwords do not match.";
        }

        return null;
      },
    );
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.email == null) {
      _showError("User not authenticated.");
      setState(() => loading = false);
      return;
    }

    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPass.text,
    );

    try {
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPass.text);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password updated successfully."),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      _showError(_mapFirebaseError(e));
    } catch (_) {
      _showError("Something went wrong. Please try again.");
    }

    setState(() => loading = false);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'wrong-password':
        return "Current password is incorrect.";
      case 'weak-password':
        return "New password is too weak.";
      case 'requires-recent-login':
        return "Please log in again and try.";
      default:
        return "Authentication failed. Please try again.";
    }
  }
}
