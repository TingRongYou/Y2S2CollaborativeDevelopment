import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/transaction/transaction_bloc.dart';
import '../bloc/transaction/transaction_state.dart';
import '../../../user/presentation/widgets/icon_mapper.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  String _searchText = "";
  String _filter = "all"; // all | income | expense

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("All Transactions")),

      body: Column(
        children: [
          // ================= SEARCH BAR =================
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search transactions...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onChanged: (value) {
                setState(() => _searchText = value.toLowerCase());
              },
            ),
          ),

          // ================= FILTER CHIPS =================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip("All", "all"),
                const SizedBox(width: 8),
                _buildFilterChip("Income", "income"),
                const SizedBox(width: 8),
                _buildFilterChip("Expense", "expense"),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // ================= TRANSACTION LIST =================
          Expanded(
            child: BlocBuilder<TransactionBloc, TransactionState>(
              builder: (context, state) {
                if (state is TransactionLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is TransactionError) {
                  return Center(child: Text(state.message));
                }

                if (state is! TransactionLoaded) {
                  return const Center(child: Text("No transactions found."));
                }

                // ---------- FILTER LOGIC ----------
                final filtered = state.transactions.where((tx) {
                  final matchesSearch =
                      tx.title.toLowerCase().contains(_searchText) ||
                      tx.subtitle.toLowerCase().contains(_searchText);

                  final matchesType = _filter == "all"
                      ? true
                      : _filter == "income"
                      ? tx.amount > 0
                      : tx.amount < 0;

                  return matchesSearch && matchesType;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text("No matching transactions"));
                }

                // ---------- GROUP BY DATE ----------
                final today = DateTime.now();
                final yesterday = today.subtract(const Duration(days: 1));

                bool isSameDay(DateTime a, DateTime b) {
                  return a.year == b.year &&
                      a.month == b.month &&
                      a.day == b.day;
                }

                final todayTx = filtered
                    .where((t) => isSameDay(t.timestamp, today))
                    .toList();

                final yesterdayTx = filtered
                    .where((t) => isSameDay(t.timestamp, yesterday))
                    .toList();

                final earlierTx = filtered
                    .where(
                      (t) =>
                          !isSameDay(t.timestamp, today) &&
                          !isSameDay(t.timestamp, yesterday),
                    )
                    .toList();

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (todayTx.isNotEmpty) ...[
                      _buildSectionHeader("Today"),
                      ...todayTx.map(_buildTransactionTile),
                    ],

                    if (yesterdayTx.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildSectionHeader("Yesterday"),
                      ...yesterdayTx.map(_buildTransactionTile),
                    ],

                    if (earlierTx.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildSectionHeader("Earlier"),
                      ...earlierTx.map(_buildTransactionTile),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ================= FILTER CHIP =================
  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filter == value;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: Colors.deepPurple.shade100,
      onSelected: (_) {
        setState(() => _filter = value);
      },
    );
  }

  // ================= SECTION HEADER =================
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  // ================= TRANSACTION TILE =================
  Widget _buildTransactionTile(tx) {
    final isNegative = tx.amount < 0;

    return Column(
      children: [
        ListTile(
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.deepPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(mapTransactionIcon(tx.icon), color: Colors.deepPurple),
          ),
          title: Text(tx.title),
          subtitle: Text(
            tx.subtitle,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          trailing: Text(
            "${isNegative ? '-' : '+'} RM ${tx.amount.abs().toStringAsFixed(2)}",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isNegative ? Colors.red : Colors.green,
            ),
          ),
        ),
        Divider(color: Colors.grey.shade200),
      ],
    );
  }
}
