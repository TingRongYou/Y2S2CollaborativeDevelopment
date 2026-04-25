import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../application/financial_bloc/financial_bloc.dart';
import '../../domain/entities/financial_entities.dart'; // Import BreakdownItem
import '../../../shared_access/presentation/bloc/transaction/transaction_bloc.dart';
import '../../../shared_access/presentation/bloc/transaction/transaction_state.dart';
import '../../../shared_access/domain/entities/transaction.dart'; // Import TransactionItem

class BreakdownPage extends StatelessWidget {
  const BreakdownPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Get Facade
    final facade = context.read<FinancialBloc>().facade;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Spending Breakdown", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is! TransactionLoaded || state.transactions.isEmpty) {
            return const Center(child: Text("No transactions found."));
          }

          // ---------------------------------------------------
          // ✅ PURE FACADE USAGE
          // ---------------------------------------------------
          final List<BreakdownItem> data = facade.getSpendingBreakdown(state.transactions);

          if (data.isEmpty) {
             return const Center(child: Text("No spending recorded yet."));
          }

          // Calculate total for "Total Spending" text
          double totalSpending = data.fold(0, (sum, item) => sum + item.totalAmount);

          return Column(
            children: [
              const SizedBox(height: 20),
              
              // ---------------- PIE CHART ----------------
              SizedBox(
                height: 220,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    sections: data.map((item) {
                      return PieChartSectionData(
                        color: item.color,
                        value: item.totalAmount,
                        title: "${item.percentage.toInt()}%",
                        radius: 80,
                        titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      );
                    }).toList(),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Total Label
              Text(
                "Total Spending: RM${totalSpending.toStringAsFixed(2)}",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              // ---------------- EXPANDABLE LIST ----------------
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: data.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = data[index];
                    return _buildExpandableCategoryCard(item);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ✅ THE EXPANDABLE CARD
  Widget _buildExpandableCategoryCard(BreakdownItem item) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Theme(
        // Hides the default divider lines of ExpansionTile
        data: ThemeData().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          
          // 1. THE HEADER (Category Summary)
          leading: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: item.color,
              shape: BoxShape.circle,
            ),
          ),
          title: Text(
            item.categoryName,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "RM${item.totalAmount.toStringAsFixed(0)}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              Text(
                "${item.percentage.toStringAsFixed(1)}%",
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),

          // 2. THE DROP DOWN LIST (Individual Transactions)
          children: item.transactions.map((dynamic t) {
            // Cast strictly to TransactionItem to be safe
            final tx = t as TransactionItem; 
            final dateStr = DateFormat('MMM d, h:mm a').format(tx.timestamp);
            
            return Container(
              color: Colors.grey[50], // Slightly different background
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.only(left: 50, right: 20),
                title: Text(
                  tx.title.isEmpty ? "Untitled" : tx.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(dateStr),
                trailing: Text(
                  "RM ${tx.amount.abs().toStringAsFixed(2)}",
                  style: const TextStyle(color: Colors.black87),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}