import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../bloc/shared_access/shared_access_bloc.dart';
import '../bloc/shared_access/shared_access_event.dart';
import '../bloc/shared_access/shared_access_state.dart';
import 'link_success_page.dart';

class EnterInvitationCodePage extends StatefulWidget {
  const EnterInvitationCodePage({super.key});

  @override
  State<EnterInvitationCodePage> createState() =>
      _EnterInvitationCodePageState();
}

class _EnterInvitationCodePageState extends State<EnterInvitationCodePage> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  String get _code => _controllers.map((c) => c.text).join();

  void _submit() {
    if (_code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a 6-digit code")),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("User not authenticated")));
      return;
    }

    context.read<SharedAccessBloc>().add(
      SubmitInvitationCode(code: _code, trustedUserId: user.uid),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SharedAccessBloc, SharedAccessState>(
      listener: (context, state) {
        // =========================
        // ❌ ERROR
        // =========================
        if (state is SharedAccessError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }

        // =========================
        // ✅ SUCCESS → NAVIGATE
        // =========================
        if (state is SharedAccessLinked) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => LinkSuccessPage(
                elderlyUserId: state.elderlyUserId,
                linkedUserName: state.elderlyUserName,
                age: state.age,
                relationship: state.relationship,
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final bool loading = state is SharedAccessLoading;

        return Scaffold(
          appBar: AppBar(title: const Text("Link to User Account")),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text(
                  "Enter the invitation code provided by the user",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 32),

                // =========================
                // CODE INPUT
                // =========================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (index) {
                    return SizedBox(
                      width: 45,
                      child: TextField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(counterText: ""),
                        onChanged: (value) {
                          if (value.isNotEmpty && index < 5) {
                            _focusNodes[index + 1].requestFocus();
                          }
                        },
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 32),

                // =========================
                // SUBMIT BUTTON
                // =========================
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: loading ? null : _submit,
                    child: loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text("Submit"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
