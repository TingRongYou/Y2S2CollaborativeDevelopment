import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

// Imports from your existing folders
import '../../../shared_access/presentation/bloc/transaction/transaction_bloc.dart';
import '../../../shared_access/presentation/bloc/transaction/transaction_state.dart';
import '../../../shared_access/domain/entities/transaction.dart';

class TransactionHistoryPage extends StatelessWidget {
  const TransactionHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Transaction History", 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is! TransactionLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.transactions.isEmpty) {
            return const Center(child: Text("No transactions recorded."));
          }

          // Sort transactions newest first
          final sortedList = List<TransactionItem>.from(state.transactions)
            ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sortedList.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final tx = sortedList[index];
              final isIncome = tx.amount >= 0; // Income is positive
              
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                leading: CircleAvatar(
                  backgroundColor: isIncome ? Colors.green[50] : Colors.red[50],
                  child: Icon(
                    isIncome ? Icons.add_chart : Icons.shopping_bag_outlined,
                    color: isIncome ? Colors.green : Colors.red,
                  ),
                ),
                title: Text(
                  tx.title.isEmpty ? "Untitled Activity" : tx.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Category: ${tx.icon}"), 
                    Text(
                      DateFormat('dd MMM yyyy, hh:mm a').format(tx.timestamp),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                trailing: Text(
                  "${isIncome ? '+' : '-'} RM ${tx.amount.abs().toStringAsFixed(2)}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isIncome ? Colors.green : Colors.red,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}