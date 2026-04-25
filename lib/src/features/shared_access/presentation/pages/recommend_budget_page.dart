import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../bloc/recommendation/recommendation_bloc.dart';
import '../bloc/recommendation/recommendation_event.dart';
import '../bloc/recommendation/recommendation_state.dart';

class RecommendBudgetPage extends StatefulWidget {
  final String elderlyUserId;
  final String accountId;

  const RecommendBudgetPage({
    super.key,
    required this.elderlyUserId,
    required this.accountId,
  });

  @override
  State<RecommendBudgetPage> createState() => _RecommendBudgetPageState();
}

class _RecommendBudgetPageState extends State<RecommendBudgetPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // =======================================================
  // SUBMIT RECOMMENDATION (FIXED)
  // =======================================================
  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text.trim());
    final note = _noteController.text.trim();
    final user = FirebaseAuth.instance.currentUser!;

    // 🔥 DEBUG: FETCH USER DOC
    final userDoc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(user.uid)
        .get();

    final data = userDoc.data();
    print("🔥 USER DOC DATA: $data");

    final String trustedUserName = data != null && data['name'] != null
        ? data['name']
        : 'Trusted User';

    print("🔥 USING NAME: $trustedUserName");

    context.read<RecommendationBloc>().add(
      SubmitRecommendation(
        elderlyUserId: widget.elderlyUserId,
        accountId: widget.accountId,
        amount: amount,
        note: note,
        recommendedByName: trustedUserName, // ✅ FINAL SOURCE
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Recommend Daily Budget")),
      body: BlocConsumer<RecommendationBloc, RecommendationState>(
        listener: (context, state) {
          if (state is RecommendationSubmitted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Recommendation sent")),
            );
            Navigator.pop(context);
          }

          if (state is RecommendationError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final isLoading = state is RecommendationLoading;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Recommendation for a New Daily Budget",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Amount",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),

                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        prefixText: "RM ",
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final parsed = double.tryParse(value ?? "");
                        if (parsed == null || parsed <= 0) {
                          return "Enter a valid amount";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Reason / Note",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),

                    TextFormField(
                      controller: _noteController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: "Reason or advice for this recommendation",
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const Spacer(),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isLoading
                                ? null
                                : () => Navigator.pop(context),
                            child: const Text("Cancel"),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _submit,
                            child: isLoading
                                ? const CircularProgressIndicator(
                                    strokeWidth: 2,
                                  )
                                : const Text("Submit"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
