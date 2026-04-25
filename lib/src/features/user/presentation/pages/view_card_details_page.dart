import 'package:flutter/material.dart';
import '../../../shared_access/domain/entities/financial_account.dart';

class ViewCardDetailsPage extends StatelessWidget {
  final FinancialAccount account;

  const ViewCardDetailsPage({super.key, required this.account});

  String _maskedCardNumber(String number) {
    if (number.length < 4) return "**** **** **** ****";
    return "**** **** **** ${number.substring(number.length - 4)}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Card Details"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // =================================================
            // CARD PREVIEW (MASKED)
            // =================================================
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF5A3DF5), Color(0xFF8E7BFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurple.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.credit_card, color: Colors.white, size: 32),
                  const SizedBox(height: 24),
                  Text(
                    account.cardTier,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _maskedCardNumber(account.cardNumber),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      letterSpacing: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // =================================================
            // CARD INFORMATION (FULL NUMBER)
            // =================================================
            _sectionTitle("Card Information"),
            _infoCard([
              _infoRow("Card Tier", account.cardTier),
              _infoRow("Card Number", account.cardNumber), // ✅ FULL NUMBER
            ]),

            const SizedBox(height: 20),

            // =================================================
            // ACCOUNT SUMMARY
            // =================================================
            _sectionTitle("Account Summary"),
            _infoCard([
              _iconRow(
                Icons.account_balance_wallet,
                "Current Balance",
                "RM ${account.balance.toStringAsFixed(2)}",
                valueColor: Colors.deepPurple,
              ),
              _iconRow(
                Icons.trending_up,
                "Transaction Limit",
                "RM ${account.transactionLimit.toStringAsFixed(2)}",
              ),
              _iconRow(
                Icons.notifications_active,
                "Notifications",
                account.notificationsEnabled ? "Enabled" : "Disabled",
                valueColor: account.notificationsEnabled
                    ? Colors.green
                    : Colors.red,
              ),
            ]),
          ],
        ),
      ),
    );
  }

  // =================================================
  // UI HELPERS
  // =================================================

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _infoCard(List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(children: children),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(value),
        ],
      ),
    );
  }

  Widget _iconRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: Colors.deepPurple),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
