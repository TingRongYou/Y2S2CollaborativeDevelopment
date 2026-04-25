import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/auth_bloc.dart';
import '../../auth/auth_event.dart';
import '../../auth/auth_state.dart';
import '../../../presentation/widgets/app_page_background.dart';
import '../../../presentation/widgets/custom_text_field.dart';
import '../../../presentation/widgets/primary_button.dart';
import '../../../presentation/widgets/auth_header.dart';
import '../../pages/home_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final ageController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _agreeToTerms = false;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // =========================
  // EMAIL VALIDATOR (FIXED)
  // =========================
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Email cannot be empty.";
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

  void _handleSignUp() {
    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("You must agree to the Terms & Conditions."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    context.read<AuthBloc>().add(
      AuthSignUpRequested(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        age: int.parse(ageController.text.trim()),
        password: passwordController.text.trim(),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    ageController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }

        if (state is AuthSuccess) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return AppPageBackground(
          title: "Create Account",
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: AuthHeader(
                    title: "Let’s Get Started!",
                    subtitle: "Create your FinGuard account",
                  ),
                ),
                const SizedBox(height: 28),

                // =========================
                // FULL NAME
                // =========================
                CustomTextField(
                  controller: nameController,
                  label: "Full Name",
                  hintText: "Enter your full name",
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Name cannot be empty.";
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
                  controller: emailController,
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
                  controller: phoneController,
                  label: "Phone Number",
                  hintText: "012XXXXXXX",
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Phone number cannot be empty.";
                    }
                    if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                      return "Phone must contain digits only.";
                    }
                    if (!value.startsWith('01')) {
                      return "Phone number must start with 01.";
                    }
                    if (value.length < 10 || value.length > 11) {
                      return "Phone number must be 10–11 digits.";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // =========================
                // AGE
                // =========================
                CustomTextField(
                  controller: ageController,
                  label: "Age",
                  hintText: "Enter your age",
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Age cannot be empty.";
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
                const SizedBox(height: 16),

                // =========================
                // PASSWORD
                // =========================
                CustomTextField(
                  controller: passwordController,
                  label: "Password",
                  hintText: "Enter a strong password",
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Password cannot be empty.";
                    }
                    if (value.length < 8) {
                      return "Password must be at least 8 characters.";
                    }
                    final regex = RegExp(r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d).+$');
                    if (!regex.hasMatch(value)) {
                      return "Password must include uppercase, lowercase, and a number.";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // =========================
                // CONFIRM PASSWORD
                // =========================
                CustomTextField(
                  controller: confirmPasswordController,
                  label: "Confirm Password",
                  hintText: "Re-enter your password",
                  obscureText: _obscureConfirmPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Confirm password cannot be empty.";
                    }
                    if (value != passwordController.text) {
                      return "Passwords do not match.";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // =========================
                // TERMS & CONDITIONS
                // =========================
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _agreeToTerms,
                      onChanged: (value) {
                        setState(() {
                          _agreeToTerms = value ?? false;
                        });
                      },
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, "/terms");
                        },
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 13,
                            ),
                            children: const [
                              TextSpan(
                                text:
                                    "By creating an account, you agree to our ",
                              ),
                              TextSpan(
                                text: "Terms & Conditions",
                                style: TextStyle(
                                  color: Colors.deepPurple,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // =========================
                // BUTTON
                // =========================
                PrimaryButton(
                  text: "Create Account",
                  isLoading: isLoading,
                  onPressed: _agreeToTerms ? _handleSignUp : null,
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}
