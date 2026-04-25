import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

// Imports
import '../../application/financial_bloc/financial_bloc.dart';
import '../../domain/entities/financial_entities.dart';
import '../../../user/presentation/state/user_bloc.dart'; // To get userId
import '../../../user/presentation/state/user_state.dart';

class SimulationPage extends StatefulWidget {
  const SimulationPage({super.key});

  @override
  State<SimulationPage> createState() => _SimulationPageState();
}

class _SimulationPageState extends State<SimulationPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _rateController = TextEditingController();
  final _yearsController = TextEditingController();
  final _currencyFormat = NumberFormat.currency(symbol: "RM ", decimalDigits: 2);
  final _dateFormat = DateFormat('MMM yyyy'); 

  @override
  void initState() {
    super.initState();
    context.read<FinancialBloc>().add(ClearSimulationEvent());
    
    // ✅ NEW: Start listening to history when page opens
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      context.read<FinancialBloc>().add(SubscribeToHistoryEvent(userState.user.userId));
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _rateController.dispose();
    _yearsController.dispose();
    super.dispose();
  }

  // --- ACTIONS ---

  void _resetForm() {
    _amountController.clear();
    _rateController.clear();
    _yearsController.clear();
    context.read<FinancialBloc>().add(ClearSimulationEvent());
    FocusScope.of(context).unfocus();
  }

  void _onCalculate() {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      
      // ✅ NEW: Get User ID to enable auto-save
      final userState = context.read<UserBloc>().state;
      
      // Default to empty string if user not loaded (or handle error)
      String userId = '';
      if (userState is UserLoaded) {
        userId = userState.user.userId; // Use .uid or .id
      }

      context.read<FinancialBloc>().add(
            CalculateLoanSimulationEvent(
              double.parse(_amountController.text),
              double.parse(_rateController.text),
              int.parse(_yearsController.text),
              userId, // ✅ PASS USER ID HERE
            ),
          );
    }
  }

  // ✅ NEW: Show History Sheet
  void _showHistoryModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const HistoryBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("What-If Simulation", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // ✅ History Button
          IconButton(
            icon: const Icon(Icons.history, color: Colors.black),
            onPressed: () => _showHistoryModal(context),
          ),
          // Reset Button
          TextButton(
            onPressed: _resetForm,
            child: const Text("Reset", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          )
        ],
      ),
      body: BlocBuilder<FinancialBloc, FinancialState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildInputField(controller: _amountController, hint: "Loan Amount", icon: Icons.attach_money),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(child: _buildInputField(controller: _yearsController, hint: "Years", icon: Icons.calendar_today)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildInputField(controller: _rateController, hint: "Rate (%)", icon: Icons.percent)),
                  ]),
                  
                  const SizedBox(height: 30),
                  
                  ElevatedButton(
                    onPressed: _onCalculate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black, 
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Calculate Impact", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  if (state.simulationResult != null) ...[
                    _buildResultsSection(state.simulationResult!),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle, size: 16, color: Colors.green),
                        SizedBox(width: 5),
                        Text(
                          "Auto-saved to History",
                          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ]
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // DUPLICATED HELPERS (Paste previous helpers here: _buildInputField, _buildResultRow, _buildResultsSection)
  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      // Still show numeric keyboard for better UX, but doesn't block letters
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      
      // VALIDATION LOGIC
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "This field cannot be empty";
        }

        // Check if the input is a valid number (integer or decimal)
        final number = num.tryParse(value);
        if (number == null) {
          return "Please enter a valid number (e.g., 123.45)";
        }

        // Check for negative values
        if (number < 0) {
          return "Negative values are not allowed";
        }
        
        // Check for zero (if applicable to your finance logic)
        if (number == 0) {
          return "Value must be greater than zero";
        }

        return null; // Return null if the input is valid
      },
      
      decoration: InputDecoration(
        labelText: hint,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        // errorStyle allows you to customize the look of the error message
        errorStyle: const TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildResultsSection(LoanSimulationResult result) {
    return Column(
      children: [
        Text("Estimated Monthly", style: TextStyle(color: Colors.grey[600], fontSize: 14)),
        Text(
          _currencyFormat.format(result.monthlyPayment), 
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF4A3780))
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: [
                PieChartSectionData(color: Colors.teal, value: result.totalPayment - result.totalInterest, title: "Principal", radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                PieChartSectionData(color: Colors.orange, value: result.totalInterest, title: "Interest", radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
        _buildResultRow("Total Payment", _currencyFormat.format(result.totalPayment)),
        const Divider(),
        _buildResultRow("Total Interest", _currencyFormat.format(result.totalInterest)),
        const Divider(),
        _buildResultRow("Payoff Date", _dateFormat.format(result.payoffDate)),
      ],
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ✅ UPDATED WIDGET: History List with Trash Bin Icon
class HistoryBottomSheet extends StatelessWidget {
  const HistoryBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: 500, // Height of the pop-up
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Saved Simulations",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              // Close button for the sheet
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 10),
          
          // List
          Expanded(
            child: BlocBuilder<FinancialBloc, FinancialState>(
              builder: (context, state) {
                // 1. Handle Empty State
                if (state.history.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history_toggle_off, size: 40, color: Colors.grey[300]),
                        const SizedBox(height: 10),
                        Text("No history yet.", style: TextStyle(color: Colors.grey[400])),
                      ],
                    ),
                  );
                }

                // 2. Handle List State
                return ListView.separated(
                  itemCount: state.history.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = state.history[index];
                    
                    // Format Date nicely (e.g., "Dec 21, 2025")
                    final dateStr = DateFormat('MMM d, yyyy').format(item.timestamp);

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      
                      // LEFT SIDE: Icon
                      leading: CircleAvatar(
                        backgroundColor: Colors.teal.withOpacity(0.1),
                        child: const Icon(Icons.attach_money, color: Colors.teal, size: 20),
                      ),
                      
                      // MIDDLE: Details
                      title: Text(
                        "RM ${item.monthlyPayment.toStringAsFixed(2)} / mo",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Loan: ${item.amount.toStringAsFixed(0)}  •  Rate: ${item.rate}%  •  ${item.years} Yrs"),
                          Text(dateStr, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                        ],
                      ),
                      
                      // RIGHT SIDE: Trash Bin Delete Button
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () {
                          // Confirmation Dialog (Optional but recommended)
                          _showDeleteConfirmation(context, item.id!);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Simulation?"),
        content: const Text("This cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              // ✅ Trigger Delete Event
              context.read<FinancialBloc>().add(DeleteHistoryEvent(docId));
              Navigator.pop(ctx);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}