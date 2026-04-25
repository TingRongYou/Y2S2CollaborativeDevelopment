import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../user/presentation/state/user_bloc.dart';
import '../../../user/presentation/state/user_state.dart';
import '../../domain/entities/transaction.dart';
import '../bloc/transaction/transaction_bloc.dart';
import '../bloc/transaction/transaction_event.dart';
import '../../../user/data/datasources/transaction_remote_datasource.dart';
import '../../../financial optimization/data/repositories/firestore_financial_repository.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();

  final titleCtrl = TextEditingController();
  final subtitleCtrl = TextEditingController();
  final amountCtrl = TextEditingController();

  String _selectedIcon = "payment";
  bool _isMonthlyFixed = false;

  final icons = {
    "food": Icons.fastfood,
    "pharmacy": Icons.local_pharmacy,
    "store": Icons.storefront,
    "income": Icons.savings,
    "payment": Icons.payment,
    "cash_flow": Icons.currency_exchange,
  };

  @override
  void dispose() {
    titleCtrl.dispose();
    subtitleCtrl.dispose();
    amountCtrl.dispose();
    super.dispose();
  }

  // =================================================
  // SUBMIT TRANSACTION (FULL CORRECTED CODE)
  // =================================================
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final userState = context.read<UserBloc>().state;
    if (userState is! UserLoaded) return;

    final user = userState.user;
    final financeAccountId = user.financeAccountId;

    if (financeAccountId.isEmpty) {
      _showError("Financial account not found.");
      return;
    }

    final double positiveAmount = double.tryParse(amountCtrl.text.trim()) ?? 0;
    if (positiveAmount <= 0) {
      _showError("Enter a valid amount.");
      return;
    }

    // 1. Prepare types
    final bool isIncomeType = _selectedIcon == "income" || _selectedIcon == "cash_flow";
    double finalAmount = isIncomeType ? positiveAmount : -positiveAmount;
    String finalIcon = _selectedIcon;

    try {
      // 2. SAVE TRANSACTION (This works for everyone)
      final tx = TransactionItem(
        id: "",
        title: titleCtrl.text.trim(),
        subtitle: subtitleCtrl.text.trim(),
        amount: finalAmount,
        icon: finalIcon,
        timestamp: DateTime.now(),
        userId: user.userId,
        isFixed: _isMonthlyFixed,
      );

      await TransactionRemoteDataSource(FirebaseFirestore.instance)
          .addTransaction(tx.toJson());

      // 3. UPDATE BALANCE
      await FirebaseFirestore.instance
          .collection("financial_account")
          .doc(financeAccountId)
          .update({"balance": FieldValue.increment(finalAmount)});

      // 4. THE FIX: SAFE GOAL LOGIC
      // We wrap this in its own try-catch so if "No Goal Found", it doesn't stop the success message.
      try {
        await context.read<FirestoreFinancialRepository>()
            .checkAndTriggerNotifications(positiveAmount, _selectedIcon);
        
        await _handleFinancialGoalLogic(positiveAmount);
      } catch (goalError) {
        // If User 2 has no goal, we just print the error and MOVE ON
        debugPrint("Goal logic skipped (No goal found or error): $goalError");
      }

      // 5. REFRESH BLOC
      context.read<TransactionBloc>().add(LoadTransactions(user.userId));

      if (!mounted) return;

      // 6. SHOW SUCCESS MESSAGE (Now guaranteed to run)
      String successMsg = "Transaction added successfully ✅";
      if (_isMonthlyFixed && isIncomeType) {
        successMsg = "Transaction added successfully and Fixed income added to Main Goal ✅";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMsg),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) Navigator.popUntil(context, (route) => route.isFirst);

    } catch (e) {
      _showError("Failed to save: $e");
    }
  }

  // =================================================
  // FINANCIAL GOAL LOGIC (REMOVED INTERNAL SNACKBARS)
  // =================================================
  Future<void> _handleFinancialGoalLogic(double amount) async {
    final subtitle = subtitleCtrl.text.toLowerCase();
    final bool isIncome = _selectedIcon == "income" || _selectedIcon == "cash_flow";

    final bool hasKeywords =
        subtitle.contains("goal") ||
        subtitle.contains("save") ||
        subtitle.contains("deposit") ||
        subtitle.contains("fund");

    // Perform data updates ONLY. The UI is now handled in _submit.
    if (_isMonthlyFixed && _selectedIcon == "income") {
      await context.read<FirestoreFinancialRepository>().addIncomeToMainGoal(amount);
      return; 
    }

    if (isIncome && hasKeywords) {
      await _showAddToGoalDialog(amount);
    }
  }

Future<void> _showAddToGoalDialog(double amount) async {
    // FIX 1: Capture the repository using the parent 'context' BEFORE opening the dialog.
    // This ensures we have the valid instance regardless of where the dialog sits in the tree.
    final financialRepo = context.read<FirestoreFinancialRepository>();
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog( // Renamed to dialogContext for clarity
        title: const Text("Financial Goal Detected"),
        content: Text(
          "Add RM ${amount.toStringAsFixed(2)} to your Main Financial Goal?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("No"),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // FIX 2: Show a loading indicator or block double clicks (Optional but recommended)
                
                // Execute the save function using the captured repo instance
                await financialRepo.addIncomeToMainGoal(amount);

                // Close the dialog
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }

                // Show Success SnackBar
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text("Amount added to Main Goal"),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                // FIX 3: Add Error Handling so you know if it fails
                print("Error saving to goal: $e"); // Check your debug console
                
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext); // Close dialog even on error
                }
                
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text("Failed to save: $e"),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text("Yes"),
          ),
        ],
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  // =================================================
  // UI (unchanged)
  // =================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Transaction"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: "Title"),
                      validator: (v) =>
                          v == null || v.isEmpty ? "Required" : null,
                    ),
                    TextFormField(
                      controller: subtitleCtrl,
                      decoration: const InputDecoration(labelText: "Subtitle"),
                    ),
                    TextFormField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Amount (RM)",
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 20),
                    SwitchListTile(
                      value: _isMonthlyFixed,
                      title: const Text("Fixed Monthly"),
                      subtitle: const Text(
                        "Auto-debit for subscription / fixed income",
                      ),
                      activeColor: Colors.deepPurple,
                      onChanged: (v) => setState(() => _isMonthlyFixed = v),
                    ),
                    const SizedBox(height: 20),
                    const Text("Select Icon"),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      children: icons.entries.map((e) {
                        return ChoiceChip(
                          label: Icon(e.value),
                          selected: _selectedIcon == e.key,
                          onSelected: (_) =>
                              setState(() => _selectedIcon = e.key),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  "Add Transaction",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}