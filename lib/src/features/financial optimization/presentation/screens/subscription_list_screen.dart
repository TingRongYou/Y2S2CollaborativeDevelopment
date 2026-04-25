import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

// --- 1. ABSOLUTE IMPORTS (Fixes "Uri does not exist" errors) ---
// We use 'package:finguard' so Flutter knows exactly where to look.
import 'package:finguard/src/features/shared_access/presentation/bloc/transaction/transaction_bloc.dart';
import 'package:finguard/src/features/shared_access/presentation/bloc/transaction/transaction_state.dart'; 
import 'package:finguard/src/features/shared_access/domain/entities/transaction.dart';

class SubscriptionListScreen extends StatefulWidget {
  const SubscriptionListScreen({super.key});

  @override
  State<SubscriptionListScreen> createState() => _SubscriptionListScreenState();
}

class _SubscriptionListScreenState extends State<SubscriptionListScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("My Subscriptions", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          } 
          
          if (state is TransactionLoaded) {
            // --- OOAD PRINCIPLE: Encapsulation ---
            // We use the extension method defined at the bottom.
            // The UI doesn't know *how* to filter, it just asks for subscriptions.
            final subs = state.transactions.onlySubscriptions(); 
            final total = subs.calculateTotalFixedCost();

            if (subs.isEmpty) {
              return const _EmptySubscriptionView(); // Separated into its own widget
            }

            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  _SummaryHeader(total: total), // Separated into its own widget
                  const SizedBox(height: 30),
                  Expanded(
                    child: ListView.separated(
                      itemCount: subs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 15),
                      itemBuilder: (context, index) {
                        return _SubscriptionCard(item: subs[index]);
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _InfoFooter(),
                ],
              ),
            );
          }
          
          return const Center(child: Text("Unable to load data"));
        },
      ),
    );
  }
}

// ==============================================================================
// OOAD & DESIGN PATTERNS IMPLEMENTATION
// ==============================================================================

// 1. EXTENSION PATTERN (Open/Closed Principle)
// We extend the functionality of List<TransactionItem> without modifying the original class.
extension SubscriptionLogic on List<TransactionItem> {
  List<TransactionItem> onlySubscriptions() {
    return where((tx) => tx.icon == 'subscription').toList();
  }

  double calculateTotalFixedCost() {
    return fold(0.0, (sum, item) => sum + item.amount.abs());
  }
}

// 2. COMPOSITE PATTERN (UI Decomposition)
// Breaking the UI into smaller, single-responsibility widgets.

class _EmptySubscriptionView extends StatelessWidget {
  const _EmptySubscriptionView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.money_off, size: 64, color: Colors.grey),
          SizedBox(height: 10),
          Text("No subscriptions found.", style: TextStyle(color: Colors.grey)),
          SizedBox(height: 5),
          Text("Add a transaction with the 'Subscription' icon.", style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  final double total;
  const _SummaryHeader({required this.total});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text("TOTAL MONTHLY FIXED:", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Text("RM ${total.toStringAsFixed(2)}", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _SubscriptionCard extends StatelessWidget {
  final TransactionItem item;
  const _SubscriptionCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMM').format(item.timestamp);
    final amountStr = "RM ${item.amount.abs().toStringAsFixed(2)}";

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.subscriptions_rounded, size: 20, color: Colors.deepPurple),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 5),
                  Text("Date: $dateStr", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ],
          ),
          Text(amountStr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}

class _InfoFooter extends StatelessWidget {
  const _InfoFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.blue[50], 
        borderRadius: BorderRadius.circular(10), 
        border: Border.all(color: Colors.blue.shade200)
      ),
      child: Row(
        children: const [
          Icon(Icons.info_outline, color: Colors.blue),
          SizedBox(width: 10),
          Expanded(child: Text("These items are filtered from your transaction history.")),
        ],
      ),
    );
  }
}