import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../shared_access/presentation/bloc/financial/financial_account_bloc.dart';
import '../../../shared_access/presentation/bloc/financial/financial_account_state.dart';

class FinancialAccountPage extends StatelessWidget {
  const FinancialAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),

      appBar: AppBar(
        title: const Text(
          "Financial Account",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),

      body: BlocBuilder<FinancialAccountBloc, FinancialAccountState>(
        builder: (context, state) {
          if (state is FinancialAccountLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is FinancialAccountError) {
            return Center(
              child: Text(
                "Failed to load account details",
                style: TextStyle(color: Colors.red.shade400),
              ),
            );
          }

          if (state is! FinancialAccountLoaded) {
            return const SizedBox.shrink();
          }

          final acc = state.account;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // ================================
                // MAIN BALANCE CARD
                // ================================
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5A3DF5), Color(0xFF7C5CFA)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple.withOpacity(0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        acc.cardTier,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Text(
                        acc.cardNumber,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),

                      Text(
                        "Account Balance",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 6),

                      Text(
                        "RM ${acc.balance.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // ================================
                // DETAILS SECTION
                // ================================
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Account Details",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                _buildDetailTile(
                  title: "Daily Transaction Limit",
                  value: "RM ${acc.transactionLimit.toStringAsFixed(2)}",
                  icon: Icons.lock_clock_outlined,
                ),

                _buildDetailTile(
                  title: "Notifications Enabled",
                  value: acc.notificationsEnabled ? "Enabled" : "Disabled",
                  icon: Icons.notifications_active_outlined,
                ),

                _buildDetailTile(
                  title: "Card Number",
                  value: acc.cardNumber,
                  icon: Icons.credit_card,
                ),

                _buildDetailTile(
                  title: "Card Tier",
                  value: acc.cardTier,
                  icon: Icons.stars,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------------------
  // NICE DETAIL ROW WIDGET
  // ---------------------------
  Widget _buildDetailTile({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 26, color: Colors.deepPurple),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF5A3DF5),
            ),
          ),
        ],
      ),
    );
  }
}
