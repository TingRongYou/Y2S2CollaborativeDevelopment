import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../shared_access/domain/entities/financial_account.dart';

class ManageBalancePage extends StatefulWidget {
  final FinancialAccount account;

  const ManageBalancePage({super.key, required this.account});

  @override
  State<ManageBalancePage> createState() => _ManageBalancePageState();
}

class _ManageBalancePageState extends State<ManageBalancePage> {
  final TextEditingController amountCtrl = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    amountCtrl.dispose();
    super.dispose();
  }

  // ============================================================
  // ADD FUNDS
  // ============================================================
  Future<void> _addFunds() async {
    final double amount = double.tryParse(amountCtrl.text.trim()) ?? 0;

    if (amount <= 0) {
      _showError("Enter a valid amount");
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseFirestore.instance
          .collection("financial_account")
          // ✅ CORRECT FIELD
          .doc(widget.account.documentId)
          .update({"balance": FieldValue.increment(amount)});

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Balance updated successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        _showError("Failed to update balance. Please try again.");
      }
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  // ============================================================
  // UI
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Balance"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Current Balance",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              "RM ${widget.account.balance.toStringAsFixed(2)}",
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Add Amount (RM)",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : _addFunds,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        "Add Funds",
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
