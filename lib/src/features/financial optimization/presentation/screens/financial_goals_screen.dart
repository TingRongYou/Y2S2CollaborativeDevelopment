import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

// ABSOLUTE IMPORTS
import 'package:finguard/src/features/financial optimization/domain/entities/financial_goal_entity.dart';
import 'package:finguard/src/features/financial optimization/presentation/bloc/financial_optimization_bloc.dart';
import 'package:finguard/src/features/financial optimization/data/repositories/firestore_financial_repository.dart';
// IMPORT NEW SCREEN
import 'package:finguard/src/features/financial optimization/presentation/screens/new_goal_screen.dart'; 

class FinancialGoalsScreen extends StatefulWidget {
  const FinancialGoalsScreen({super.key});

  @override
  State<FinancialGoalsScreen> createState() => _FinancialGoalsScreenState();
}

class _FinancialGoalsScreenState extends State<FinancialGoalsScreen> {
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<FinancialOptimizationBloc>().add(LoadGoals());
  }

  // --- ACTIONS ---
  Future<void> _setAsMain(String id) async {
    final bloc = context.read<FinancialOptimizationBloc>();
    if (bloc.repository is FirestoreFinancialRepository) {
      await (bloc.repository as FirestoreFinancialRepository).setMainGoal(id);
      _loadData();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Main Goal Updated")));
    }
  }

  Future<void> _deleteGoal(String id) async {
    final bloc = context.read<FinancialOptimizationBloc>();
    if (bloc.repository is FirestoreFinancialRepository) {
      await (bloc.repository as FirestoreFinancialRepository).deleteGoal(id);
      _loadData();
    }
  }

  // --- NEW: FULL TRANSFER DIALOG (For AppBar Button) ---
  // This version allows selecting From and To goals dynamically
  Future<void> _showFullTransferDialog() async {
      final bloc = context.read<FinancialOptimizationBloc>();
      List<FinancialGoalEntity> goals = [];
      
      if (bloc.repository is FirestoreFinancialRepository) {
        // Fetch raw list from database
        final allGoals = await (bloc.repository as FirestoreFinancialRepository).getFinancialGoals();
        
        // --- FIX: FILTER OUT COMPLETED GOALS ---
        // This matches the logic of your main list, so "hidden" or "completed" goals won't show up here.
        goals = allGoals.where((g) => !g.isCompleted).toList();
      }

      if (goals.length < 2) {
        if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Need at least 2 active goals to transfer.")));
        return;
      }

      FinancialGoalEntity? fromGoal = goals.first;
      FinancialGoalEntity? toGoal = goals[1];
      final amountCtrl = TextEditingController();

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (ctx) {
          return StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: const Text("Transfer Funds"),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<FinancialGoalEntity>(
                        value: fromGoal,
                        decoration: const InputDecoration(labelText: "From Goal"),
                        isExpanded: true,
                        items: goals.map((g) => DropdownMenuItem(
                          value: g, 
                          child: Text("${g.title} (RM ${g.currentSaved.toStringAsFixed(0)})", overflow: TextOverflow.ellipsis)
                        )).toList(),
                        onChanged: (v) => setState(() => fromGoal = v),
                      ),
                      const SizedBox(height: 10),
                      const Icon(Icons.arrow_downward, color: Colors.grey),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<FinancialGoalEntity>(
                        value: toGoal,
                        decoration: const InputDecoration(labelText: "To Goal"),
                        isExpanded: true,
                        items: goals.map((g) => DropdownMenuItem(
                          value: g, 
                          enabled: g.id != fromGoal?.id, // Disable same goal
                          child: Text(g.title, style: TextStyle(color: g.id == fromGoal?.id ? Colors.grey : Colors.black))
                        )).toList(),
                        onChanged: (v) => setState(() => toGoal = v),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: amountCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: "Amount (RM)", border: OutlineInputBorder()),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
                  ElevatedButton(
                    onPressed: () async {
                        double? amount = double.tryParse(amountCtrl.text);
                        if (amount == null || amount <= 0) return;
                        if (fromGoal == null || toGoal == null) return;
                        
                        if (amount > fromGoal!.currentSaved) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Insufficient funds")));
                          return;
                        }

                        if (bloc.repository is FirestoreFinancialRepository) {
                          await (bloc.repository as FirestoreFinancialRepository).transferBetweenGoals(fromGoal!.id, toGoal!.id, amount);
                          _loadData();
                          if (mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Transfer Successful")));
                          }
                        }
                    },
                    child: const Text("Transfer"),
                  ),
                ],
              );
            },
          );
        },
      );
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Financial Goals", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          // --- NEW: TRANSFER BUTTON ---
          IconButton(
            icon: const Icon(Icons.swap_horiz, color: Colors.deepPurple),
            tooltip: "Transfer Funds",
            onPressed: () => _showFullTransferDialog(),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.deepPurple, size: 28),
            onPressed: () {
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const NewGoalScreen())
              ).then((_) => _loadData()); 
            },
          )
        ],
      ),
      body: BlocBuilder<FinancialOptimizationBloc, FinOptState>(
        builder: (context, state) {
          if (state is FinOptLoading) return const Center(child: CircularProgressIndicator());
          
          if (state is GoalsLoaded) {
            final activeGoals = state.goals.where((g) => !g.isCompleted).toList();
            
            FinancialGoalEntity? mainGoal;
            try {
               mainGoal = activeGoals.firstWhere((g) => g.isMainGoal);
            } catch (e) {
               if(activeGoals.isNotEmpty) mainGoal = activeGoals.first;
            }

            if (activeGoals.isEmpty) return const Center(child: Text("No active goals. Add one to start!"));

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: activeGoals.length,
              separatorBuilder: (_, __) => const SizedBox(height: 15),
              itemBuilder: (context, index) {
                return _buildGoalCard(activeGoals[index], mainGoal);
              },
            );
          }
          return const Center(child: Text("Something went wrong"));
        },
      ),
    );
  }

  Widget _buildGoalCard(FinancialGoalEntity goal, FinancialGoalEntity? mainGoal) {
    final double monthlyNeeded = goal.monthlySavingNeeded;
    final String deadlineStr = DateFormat('MMM yyyy').format(goal.deadline);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: goal.isMainGoal ? const BorderSide(color: Colors.deepPurple, width: 2) : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title & Menu
            Row(
              children: [
                Expanded(
                  child: Text(goal.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ),
                if (goal.isMainGoal)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.deepPurple[50], borderRadius: BorderRadius.circular(8)),
                    child: const Text("MAIN", style: TextStyle(fontSize: 10, color: Colors.deepPurple, fontWeight: FontWeight.bold)),
                  ),
                
                // --- UPDATED MENU: REMOVED TRANSFER OPTION ---
                PopupMenuButton<String>(
                  onSelected: (val) {
                    if (val == 'main') _setAsMain(goal.id);
                    if (val == 'delete') _deleteGoal(goal.id);
                  },
                  itemBuilder: (context) => [
                    if (!goal.isMainGoal) const PopupMenuItem(value: 'main', child: Text("Set as Main")),
                    const PopupMenuItem(value: 'delete', child: Text("Delete", style: TextStyle(color: Colors.red))),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Progress Bar
            Stack(
              children: [
                Container(height: 10, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(5))),
                FractionallySizedBox(
                  widthFactor: goal.progress.clamp(0.0, 1.0), 
                  child: Container(
                    height: 10, 
                    decoration: BoxDecoration(color: goal.isMainGoal ? Colors.deepPurple : Colors.green, borderRadius: BorderRadius.circular(5))
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Amounts
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("RM ${goal.currentSaved.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                Text("Target: RM ${goal.targetAmount.toStringAsFixed(0)}", style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 15),

            // Footer: Monthly Breakdown
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(8)),
              child: Row(
                children: [
                  const Icon(Icons.savings_outlined, size: 20, color: Colors.deepOrange),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Save RM ${monthlyNeeded.toStringAsFixed(2)} / month",
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                        ),
                        Text(
                          "to reach goal by $deadlineStr",
                          style: TextStyle(fontSize: 12, color: Colors.deepOrange[300]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}