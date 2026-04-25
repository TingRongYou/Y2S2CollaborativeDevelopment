import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../user/presentation/pages/view_card_details_page.dart';
import '../../../user/presentation/pages/manage_balance_page.dart';
import '../../../shared_access/presentation/bloc/financial/financial_account_bloc.dart';
import '../../../shared_access/presentation/bloc/financial/financial_account_state.dart';

class ManageCardPage extends StatelessWidget {
  const ManageCardPage({super.key});

  String _maskedCardNumber(String cardNumber) {
    if (cardNumber.length < 4) return "****";
    return "**** **** **** ${cardNumber.substring(cardNumber.length - 4)}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Card"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<FinancialAccountBloc, FinancialAccountState>(
        builder: (context, state) {
          if (state is FinancialAccountLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is FinancialAccountError) {
            return const Center(child: Text("Failed to load card details"));
          }

          if (state is! FinancialAccountLoaded) {
            return const SizedBox.shrink();
          }

          final account = state.account;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // =================================================
                // CARD PREVIEW
                // =================================================
                Container(
                  padding: const EdgeInsets.all(22),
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
                      const Icon(
                        Icons.credit_card,
                        color: Colors.white,
                        size: 30,
                      ),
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

                const SizedBox(height: 32),

                // =================================================
                // OPTIONS
                // =================================================
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.visibility,
                          color: Colors.deepPurple,
                        ),
                        title: const Text("View Card Details"),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ViewCardDetailsPage(account: account),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),

                      ListTile(
                        leading: const Icon(
                          Icons.account_balance_wallet,
                          color: Colors.green,
                        ),
                        title: const Text("Manage Balance"),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ManageBalancePage(account: account),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
