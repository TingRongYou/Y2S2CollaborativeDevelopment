import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';

import '../state/user_bloc.dart';
import '../state/user_event.dart';
import '../state/user_state.dart';
import '../../domain/entities/user.dart';

class EditUserPage extends StatefulWidget {
  final User user;

  const EditUserPage({super.key, required this.user});

  @override
  State<EditUserPage> createState() => _EditUserPageState();
}

class _EditUserPageState extends State<EditUserPage> {
  final _formKey = GlobalKey<FormState>();

  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final ageCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final u = widget.user;

    nameCtrl.text = u.name;
    emailCtrl.text = u.email;
    phoneCtrl.text = u.phone;
    ageCtrl.text = u.age.toString();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    ageCtrl.dispose();
    super.dispose();
  }

  // =========================
  // EMAIL VALIDATOR (FIXED)
  // =========================
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Email is required.";
    }

    final email = value.trim();

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      return "Enter a valid email address.";
    }

    return null;
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;

    final updated = widget.user.copyWith(
      name: nameCtrl.text.trim(),
      email: emailCtrl.text.trim(),
      phone: phoneCtrl.text.trim(),
      age: int.parse(ageCtrl.text.trim()),
    );

    context.read<UserBloc>().add(SaveUserProfile(updated));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserSaveSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Profile updated successfully."),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        }

        if (state is UserError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is UserLoading;

        return Scaffold(
          appBar: AppBar(
            title: const Text("Edit Profile"),
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  // =========================
                  // NAME
                  // =========================
                  CustomTextField(
                    controller: nameCtrl,
                    label: "Name",
                    hintText: "Enter your name",
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Name is required.";
                      }
                      if (!RegExp(r'^[A-Za-z ]+$').hasMatch(value.trim())) {
                        return "Name can only contain letters and spaces.";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // =========================
                  // EMAIL (FIXED)
                  // =========================
                  CustomTextField(
                    controller: emailCtrl,
                    label: "Email",
                    hintText: "Enter your email",
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 16),

                  // =========================
                  // PHONE
                  // =========================
                  CustomTextField(
                    controller: phoneCtrl,
                    label: "Phone",
                    hintText: "012XXXXXXX",
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Phone number is required.";
                      }
                      if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                        return "Digits only.";
                      }
                      if (!value.startsWith('01')) {
                        return "Phone number must start with 01.";
                      }
                      if (value.length < 10 || value.length > 11) {
                        return "Phone number must be 10–11 digits.";
                      }
                      if (RegExp(r'^0+$').hasMatch(value)) {
                        return "Phone number cannot be all zeros.";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // =========================
                  // AGE
                  // =========================
                  CustomTextField(
                    controller: ageCtrl,
                    label: "Age",
                    hintText: "Enter your age",
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Age is required.";
                      }
                      final age = int.tryParse(value);
                      if (age == null) {
                        return "Age must be a number.";
                      }
                      if (age < 10 || age > 120) {
                        return "Age must be between 10 and 120.";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 30),

                  // =========================
                  // SAVE BUTTON
                  // =========================
                  PrimaryButton(
                    text: "Save Changes",
                    isLoading: isLoading,
                    onPressed: _handleSave,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
