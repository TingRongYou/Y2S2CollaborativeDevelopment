import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

// ✅ FIX: Use these "Absolute Imports" instead of "../"
// This tells Flutter exactly where to look, starting from the root of your app.

// 1. Transaction Bloc & State
import '../../../shared_access/presentation/bloc/transaction/transaction_bloc.dart';
import '../../../shared_access/presentation/bloc/transaction/transaction_state.dart';


import 'package:finguard/src/features/financial optimization/domain/entities/financial_goal_entity.dart';
import 'package:finguard/src/features/financial optimization/presentation/bloc/financial_optimization_bloc.dart';


class NewGoalScreen extends StatefulWidget {
  const NewGoalScreen({super.key});

  @override
  State<NewGoalScreen> createState() => _NewGoalScreenState();
}

class _NewGoalScreenState extends State<NewGoalScreen> {
  // Controllers
  final _customNameController = TextEditingController();
  final _targetController = TextEditingController();
  final _savedController = TextEditingController();
  final _dateController = TextEditingController();
  
  // State Variables
  DateTime? _selectedDate;
  String recommendation = "Enter details to calculate";
  String? _selectedGoalType;
  bool _isCustomGoal = false;

  // Pre-defined Goal Types
  final List<String> _goalTypes = [
    'Buy a Car',
    'Buy a House',
    'Wedding',
    'Travel',
    'Education',
    'Emergency Fund',
    'Others'
  ];

  @override
  void dispose() {
    _customNameController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  // --- 1. NEW: 15% RULE ESTIMATION ---
  // Calculates ETA based on 15% of income
String get _smartEstimation {
    // 1. Get the Transaction State
    final txState = context.read<TransactionBloc>().state;
    double realIncome = 0;

    // 2. Calculate Income from Fixed Transactions
    if (txState is TransactionLoaded) {
      // Filter logic: Only transactions marked as Fixed AND Income
      final fixedIncomes = txState.transactions.where((tx) {
        return tx.isFixed == true && (tx.icon == 'income' || tx.icon == 'cash_flow');
      });

      // Sum them up
      realIncome = fixedIncomes.fold(0.0, (sum, tx) => sum + tx.amount);
    }

    // --- The rest of the logic remains the same ---
    
    double target = double.tryParse(_targetController.text) ?? 0;
    double current = double.tryParse(_savedController.text) ?? 0;

    if (target == 0) return "Enter target amount to see estimation.";
    if (current >= target) return "Goal already reached!";
    
    // Warning if no fixed income found
    if (realIncome <= 0) {
      return "No 'Fixed Income' transactions found. Add a fixed income transaction (e.g. Salary) to use this feature.";
    }

    // 15% Logic
    double monthlyContribution = realIncome * 0.15;
    double remaining = target - current;
    
    if (monthlyContribution <= 0) return "Income too low for estimation.";

    int months = (remaining / monthlyContribution).ceil();

    return "Based on 15% of your calculated fixed income (RM ${monthlyContribution.toStringAsFixed(0)}/mo), "
           "you could reach this goal in ~$months months.";
  }

  // --- 2. EXISTING: DATE-BASED CALCULATION ---
  // Calculates Monthly Savings needed based on selected Date
  void _calculateMonthlyNeed() {
    double target = double.tryParse(_targetController.text) ?? 0;
    double current = double.tryParse(_savedController.text) ?? 0;
    
    if (target < 0 || current < 0) {
      setState(() => recommendation = "Values cannot be negative.");
      return;
    }

    if (_selectedDate == null || target == 0) {
      setState(() => recommendation = "Enter target and date to calculate.");
      return;
    }

    final now = DateTime.now();
    int months = (_selectedDate!.year - now.year) * 12 + _selectedDate!.month - now.month;
    
    if (months <= 0) months = 1; 
    
    double monthlyNeed = (target - current) / months;
    
    setState(() {
      recommendation = "To reach this by ${DateFormat('MMM yyyy').format(_selectedDate!)}, "
                       "you need to save RM ${monthlyNeed.toStringAsFixed(2)} / month.";
    });
  }

  // --- SAVE LOGIC ---
  void _saveGoal() {
    String finalTitle = _isCustomGoal ? _customNameController.text : (_selectedGoalType ?? '');
    double target = double.tryParse(_targetController.text) ?? 0;
    double current = double.tryParse(_savedController.text) ?? 0;

    if (finalTitle.isEmpty) {
      _showError("Please select or enter a goal name.");
      return;
    }
    if (target <= 0) {
      _showError("Target amount must be greater than 0.");
      return;
    }
    if (_selectedDate == null) {
      _showError("Please select a deadline date.");
      return;
    }

    final newGoal = FinancialGoalEntity(
      id: '', // Firestore generates this
      title: finalTitle, 
      targetAmount: target, 
      currentSaved: current, 
      deadline: _selectedDate!,
      isMainGoal: false, // Default to false
    );

    // Trigger Bloc Event
    context.read<FinancialOptimizationBloc>().add(AddGoalEvent(newGoal));
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Goal saved successfully!"), backgroundColor: Colors.green)
    );
    Navigator.pop(context); 
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red)
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("New Goal", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)), 
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. GOAL TYPE
            const Text("Goal Name", style: TextStyle(color: Colors.grey)),
            DropdownButtonFormField<String>(
              value: _selectedGoalType,
              hint: const Text("Select a goal"),
              items: _goalTypes.map((String type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedGoalType = newValue;
                  _isCustomGoal = newValue == 'Others';
                });
              },
              decoration: const InputDecoration(border: UnderlineInputBorder()),
            ),
            
            if (_isCustomGoal) ...[
              const SizedBox(height: 15),
              _buildInput("Custom Goal Name", "e.g. New Laptop", controller: _customNameController),
            ],

            const SizedBox(height: 20),

            // 2. INPUTS (With Listeners for 15% Calculation)
            _buildInput(
              "Target Amount (RM)", "50000", 
              controller: _targetController, 
              isNumber: true,
              onChanged: (_) => setState(() => _calculateMonthlyNeed()) // Update UI immediately
            ),
            _buildInput(
              "Current Savings (RM)", "5000", 
              controller: _savedController, 
              isNumber: true,
              onChanged: (_) => setState(() => _calculateMonthlyNeed())
            ),
            
            // 3. NEW: SMART ESTIMATION BOX (15% Rule)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.blue[50], 
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue.shade100)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.lightbulb, color: Colors.orange, size: 20),
                      SizedBox(width: 8),
                      Text("Smart Estimator (15% Rule)", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(_smartEstimation, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                ],
              ),
            ),
            
            const SizedBox(height: 20),

            // 4. DATE PICKER
            GestureDetector(
              onTap: () async {
                final date = await showDatePicker(
                  context: context, 
                  initialDate: DateTime.now().add(const Duration(days: 365)), 
                  firstDate: DateTime.now(), 
                  lastDate: DateTime(2040)
                );
                if (date != null) {
                  setState(() {
                    _selectedDate = date;
                    _dateController.text = DateFormat('dd/MM/yyyy').format(date);
                    _calculateMonthlyNeed();
                  });
                }
              },
              child: AbsorbPointer(
                child: _buildInput("Deadline Date", "DD/MM/YYYY", controller: _dateController, isDate: true),
              ),
            ),

            const SizedBox(height: 20),

            // 5. MANUAL CALCULATION RESULT
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF7B8CDE), 
                borderRadius: BorderRadius.circular(10)
              ),
              child: Column(
                children: [
                  const Text("Required Monthly Savings:", style: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 10),
                  Text(
                    recommendation, 
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // 6. SAVE BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveGoal, 
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text("Save Goal", style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper Widget
  Widget _buildInput(String label, String placeholder, {
    bool isDate = false, 
    bool isNumber = false, 
    TextEditingController? controller,
    Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          TextField(
            controller: controller,
            keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
            onChanged: onChanged, 
            decoration: InputDecoration(
              hintText: placeholder,
              suffixIcon: isDate ? const Icon(Icons.calendar_today, size: 20) : null,
              border: const UnderlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}