import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/auth_bloc.dart';
import '../../auth/auth_event.dart';
import '../../auth/auth_state.dart';
import '../../../presentation/widgets/app_page_background.dart';
import '../../../presentation/widgets/custom_text_field.dart';
import '../../../presentation/widgets/primary_button.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final emailController = TextEditingController();

  void _handleResetPassword() {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      _showMessage("Please enter your email.");
      return;
    }

    context.read<AuthBloc>().add(AuthPasswordResetRequested(email));
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.blue.shade600),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        // If request succeeded, return to sign-in
        if (state is AuthInitial) {
          _showMessage("Password reset link sent! Check your email.");
        }

        // Show errors if any
        if (state is AuthError) {
          _showMessage(state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return AppPageBackground(
          title: "Forgot Password",
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Reset Your Password",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              Text(
                "Enter your email and we’ll send you a reset link",
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 32),

              CustomTextField(
                controller: emailController,
                label: "Email",
                hintText: "Enter your email",
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                text: "Send Reset Link",
                isLoading: isLoading,
                onPressed: _handleResetPassword,
              ),
              const SizedBox(height: 24),

              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Back to Sign In",
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
