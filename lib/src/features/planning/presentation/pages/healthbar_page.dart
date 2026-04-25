import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:intl/intl.dart';

import '../../application/financial_bloc/financial_bloc.dart';
import '../../domain/entities/financial_entities.dart';
import '../../../shared_access/presentation/bloc/transaction/transaction_bloc.dart';
import '../../../shared_access/presentation/bloc/transaction/transaction_state.dart';
import 'transaction_history_page.dart';

class HealthBarPage extends StatelessWidget {
  const HealthBarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final facade = context.read<FinancialBloc>().facade;
    final currency = NumberFormat.currency(symbol: "RM", decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: const Text("Cash Flow Health", style: TextStyle(color: Colors.black)), backgroundColor: Colors.white, elevation: 0, iconTheme: const IconThemeData(color: Colors.black)),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is! TransactionLoaded) return const Center(child: Text("Loading..."));

          // ✅ FACADE: Get fully calculated object
          final health = facade.getHealthStatus(state.transactions);

          // ✅ LOGIC: Use the Enum provided by the Analyzer (Not manual if/else here)
          Color barColor;
          String statusText;

          switch (health.status) {
            case HealthStatus.healthy:
              barColor = Colors.teal;
              statusText = "Healthy";
              break;
            case HealthStatus.moderate:
              barColor = Colors.orange;
              statusText = "Moderate";
              break;
            case HealthStatus.overspending:
              barColor = Colors.red;
              statusText = "Critical";
              break;
          }
          
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                LinearPercentIndicator(
                  percent: health.healthScore,
                  progressColor: barColor,
                  center: Text("RM ${health.surplus.toStringAsFixed(0)} Left"),
                  lineHeight: 22,
                  barRadius: const Radius.circular(10),
                ),
                const SizedBox(height: 10),
                Text("Status: $statusText", style: TextStyle(color: barColor, fontWeight: FontWeight.bold)),
                const SizedBox(height: 50),
                _buildRow("Total Income", currency.format(health.income)),
                _buildRow("Total Expense", currency.format(health.expense)),
                const Divider(),
                _buildRow("Surplus", currency.format(health.surplus), isBold: true),

                const Spacer(), // Pushes the button to the bottom
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const TransactionHistoryPage()),
                      );
                    },
                    icon: const Icon(Icons.history),
                    label: const Text("View Full History"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A3780),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false}) {
     return Row(children: [Text(label), Spacer(), Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal))]);
  }
}