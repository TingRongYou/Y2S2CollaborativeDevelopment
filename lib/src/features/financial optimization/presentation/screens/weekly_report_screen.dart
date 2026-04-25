import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../shared_access/presentation/bloc/transaction/transaction_bloc.dart';
import '../../../shared_access/presentation/bloc/transaction/transaction_state.dart';

class WeeklyReportScreen extends StatelessWidget {
  const WeeklyReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "Weekly Activity Report",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TransactionError) {
            return const Center(child: Text("Unable to load data"));
          }

          if (state is! TransactionLoaded || state.transactions.isEmpty) {
            return const Center(child: Text("No transactions found."));
          }

          // ---------------------------------------------------
          // 📊 DATA PROCESSING
          // ---------------------------------------------------
          final now = DateTime.now();
          final weekStart = now.subtract(const Duration(days: 7));
          final lastWeekStart = weekStart.subtract(const Duration(days: 7));

          double currentTotal = 0;
          double previousTotal = 0;
          
          // Use dynamic if you are unsure of the exact type to avoid casting issues
          final List<dynamic> riskyTransactions = [];

          for (var t in state.transactions) {
            // 1. FILTER: Ignore Income
            if (t.amount >= 0) continue;

            // 2. CHECK DATE RANGES
            if (t.timestamp.isAfter(weekStart)) {
              // --- CURRENT WEEK ---
              currentTotal += t.amount.abs();

              // Rule A: Late night (12AM - 5AM)
              bool isLateNight = t.timestamp.hour >= 0 && t.timestamp.hour < 5;
              // Rule B: High Amount (> 500)
              bool isHighAmount = t.amount.abs() > 500;

              if (isLateNight || isHighAmount) {
                riskyTransactions.add(t);
              }

            } else if (t.timestamp.isAfter(lastWeekStart) && t.timestamp.isBefore(weekStart)) {
              // --- PREVIOUS WEEK ---
              previousTotal += t.amount.abs();
            }
          }

          double diff = currentTotal - previousTotal;
          double trendPercentage = previousTotal == 0 ? 0.0 : (diff / previousTotal) * 100;
          bool isSafe = riskyTransactions.isEmpty;

          final Color statusColor = isSafe ? Colors.green : Colors.red;
          final Color bgColor = statusColor.withOpacity(0.1);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // STATUS CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: bgColor,
                    border: Border.all(color: statusColor, width: 2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        isSafe ? Icons.check_circle : Icons.warning_rounded,
                        size: 60,
                        color: statusColor,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isSafe ? "ALL SAFE" : "RISK DETECTED",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isSafe 
                            ? "No anomalies found." 
                            : "${riskyTransactions.length} abnormal transactions found.",
                        style: TextStyle(color: statusColor.withOpacity(0.8)),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // SPENDING TREND TILE
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    title: const Text("Total Spent (Last 7 Days)", style: TextStyle(fontSize: 16, color: Colors.black54)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        trendPercentage <= 0 ? "📉 Spending decreased" : "📈 Spending increased",
                        style: TextStyle(
                          color: trendPercentage <= 0 ? Colors.green : Colors.orange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    trailing: Text(
                      "RM ${currentTotal.toStringAsFixed(2)}",
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // RISKY TRANSACTIONS LIST
                if (!isSafe) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Text("Review Needed:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 16)),
                    ),
                  ),
                  
                  ...riskyTransactions.map((tx) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.red.withOpacity(0.2)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
                        child: const Icon(Icons.warning_amber_rounded, color: Colors.red),
                      ),
                      // 🛠️ FIX IS HERE: Swapped 'merchant' for 'title'
                      // If 'title' fails, try 'description' or 'name'
                      title: Text(
                        tx.title, 
                        style: const TextStyle(fontWeight: FontWeight.w600)
                      ),
                      subtitle: Text(DateFormat('EEEE, h:mm a').format(tx.timestamp)),
                      trailing: Text(
                        "RM ${tx.amount.abs().toStringAsFixed(2)}",
                        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  )),
                ]
              ],
            ),
          );
        },
      ),
    );
  }
}