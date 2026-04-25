import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/transaction/transaction_bloc.dart';
import '../bloc/transaction/transaction_event.dart';
import '../bloc/transaction/transaction_state.dart';
import '../../domain/entities/transaction.dart';
import '../pages/add_transaction_page.dart';

class SpendingSummaryPage extends StatefulWidget {
  final String elderlyUserId;

  /// 🔒 TRUE = trusted user (read-only)
  /// ✏️ FALSE = primary user
  final bool isReadOnly;

  const SpendingSummaryPage({
    super.key,
    required this.elderlyUserId,
    required this.isReadOnly,
  });

  @override
  State<SpendingSummaryPage> createState() => _SpendingSummaryPageState();
}

class _SpendingSummaryPageState extends State<SpendingSummaryPage> {
  /// ✅ DEFAULT = TODAY
  DateTime _selectedDate = DateTime.now();

  /// all | income | expense
  String _typeFilter = "all";

  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(LoadTransactions(widget.elderlyUserId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(title: const Text("Spending Summary")),

      // ✅ FAB ONLY FOR PRIMARY USER
      floatingActionButton: widget.isReadOnly
          ? null
          : FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddTransactionPage()),
                );
              },
              child: const Icon(Icons.add),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =============================
              // DATE SELECTOR
              // =============================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Date",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      DateFormat("EEEE, d MMM yyyy").format(_selectedDate),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // =============================
              // TYPE FILTER
              // =============================
              Row(
                children: [
                  _buildTypeChip("All", "all"),
                  const SizedBox(width: 8),
                  _buildTypeChip("Income", "income"),
                  const SizedBox(width: 8),
                  _buildTypeChip("Expense", "expense"),
                ],
              ),

              const SizedBox(height: 16),

              // =============================
              // DAILY TRANSACTIONS
              // =============================
              Expanded(
                child: BlocBuilder<TransactionBloc, TransactionState>(
                  builder: (context, state) {
                    if (state is TransactionLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is TransactionError) {
                      return Center(child: Text(state.message));
                    }

                    if (state is TransactionLoaded) {
                      final filtered = _applyFilters(state.transactions);

                      if (filtered.isEmpty) {
                        return const Center(
                          child: Text("No transactions found"),
                        );
                      }

                      final total = filtered.fold<double>(
                        0,
                        (sum, t) => t.amount < 0 ? sum + t.amount.abs() : sum,
                      );

                      return ListView(
                        children: [
                          // -------- DAILY TOTAL --------
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DateFormat(
                                    "EEEE, d MMM",
                                  ).format(_selectedDate),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  "RM ${total.toStringAsFixed(2)}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.deepPurple,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          ...filtered.map(
                            (t) => _TransactionTile(transaction: t),
                          ),
                        ],
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =======================================================
  // HELPERS
  // =======================================================

  /// 📅 Pick a specific date
  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: "Select date",
    );

    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  /// 🔍 Apply date + income/expense filter
  List<TransactionItem> _applyFilters(List<TransactionItem> transactions) {
    return transactions.where((t) {
      final sameDay =
          t.timestamp.year == _selectedDate.year &&
          t.timestamp.month == _selectedDate.month &&
          t.timestamp.day == _selectedDate.day;

      if (!sameDay) return false;

      if (_typeFilter == "income") return t.amount > 0;
      if (_typeFilter == "expense") return t.amount < 0;

      return true;
    }).toList();
  }

  Widget _buildTypeChip(String label, String value) {
    return ChoiceChip(
      label: Text(label),
      selected: _typeFilter == value,
      onSelected: (_) {
        setState(() => _typeFilter = value);
      },
    );
  }
}

// =======================================================
// TRANSACTION TILE
// =======================================================
class _TransactionTile extends StatelessWidget {
  final TransactionItem transaction;

  const _TransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isExpense = transaction.amount < 0;

    return Card(
      child: ListTile(
        leading: Icon(
          Icons.receipt_long,
          color: isExpense ? Colors.red : Colors.green,
        ),
        title: Text(transaction.title),
        subtitle: Text(transaction.subtitle),
        trailing: Text(
          "RM ${transaction.amount.abs().toStringAsFixed(2)}",
          style: TextStyle(
            color: isExpense ? Colors.red : Colors.green,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
