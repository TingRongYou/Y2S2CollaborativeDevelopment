import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// 1. Import Entities
import 'package:finguard/src/features/financial optimization/domain/entities/budget_entity.dart';

// 2. Import BLoCs
import 'package:finguard/src/features/financial optimization/presentation/bloc/financial_optimization_bloc.dart';
import 'package:finguard/src/features/user/presentation/state/user_bloc.dart'; 
import 'package:finguard/src/features/user/presentation/state/user_state.dart';

// 3. Import Screens
import 'weekly_report_screen.dart';
import 'financial_goals_screen.dart';
import 'subscription_list_screen.dart'; 
import 'package:finguard/src/features/shared_access/presentation/pages/alerts_page.dart';

class BudgetDashboardScreen extends StatefulWidget {
  const BudgetDashboardScreen({super.key});

  @override
  State<BudgetDashboardScreen> createState() => _BudgetDashboardScreenState();
}

class _BudgetDashboardScreenState extends State<BudgetDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load Dashboard Data (Triggers the repository calculation)
    context.read<FinancialOptimizationBloc>().add(LoadDashboard());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          // 1. THE CUSTOM ROUNDED HEADER
          _buildHeader(context),

          // 2. THE DASHBOARD CONTENT
          Expanded(
            child: BlocBuilder<FinancialOptimizationBloc, FinOptState>(
              builder: (context, state) {
                if (state is FinOptLoading) {
                  return const Center(child: CircularProgressIndicator());
                } 
                else if (state is FinOptError) {
                  return Center(child: Text(state.message));
                } 
                else if (state is DashboardLoaded) {
                  return SingleChildScrollView(
                    child: _buildDashboardContent(context, state.budget),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- CUSTOM HEADER ---
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 30),
      decoration: const BoxDecoration(
        color: Color(0xFF4A3780),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 15),
          const CircleAvatar(
            radius: 25,
            backgroundColor: Colors.white24,
            child: Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocBuilder<UserBloc, UserState>(
                builder: (context, state) {
                  String displayName = "User";
                  if (state is UserLoaded) {
                    displayName = state.user.name;
                  }
                  return Text(
                    "Hi, $displayName",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
              const Text(
                "Financial Planner",
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          const Spacer(),

          // ✅ UPDATED: Notification icon now navigates to AlertsPage
          BlocBuilder<UserBloc, UserState>(
            builder: (context, state) {
              return IconButton(
                icon: const Icon(Icons.notifications, color: Colors.white),
                onPressed: () {
                  if (state is UserLoaded) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AlertsPage(
                          trustedUserId: state.user.userId, // ✅ Passing the required ID
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("User data not loaded yet")),
                    );
                  }
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardContent(BuildContext context, BudgetEntity budget) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Daily Recommendation Card (With Remaining Amount Logic)
          _buildDailyRecommendationCard(budget),
          
          const SizedBox(height: 20),
          
          // 1. Weekly Report Button
          _buildNavButton(
            context,
            icon: Icons.pie_chart,
            color: Colors.pinkAccent,
            title: "Weekly Report",
            onTap: () {
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const WeeklyReportScreen())
              ).then((_) {
                if (context.mounted) context.read<FinancialOptimizationBloc>().add(LoadDashboard());
              });
            },
          ),
          const SizedBox(height: 12),

          // 2. My Subscription Button
          _buildNavButton(
            context,
            icon: Icons.subscriptions,
            color: Colors.black87,
            title: "My Subscription",
            onTap: () {
               Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const SubscriptionListScreen()) 
              ).then((_) {
                if (context.mounted) context.read<FinancialOptimizationBloc>().add(LoadDashboard());
              });
            },
          ),
          const SizedBox(height: 12),

          // 3. Financial Goal Button
          _buildNavButton(
            context,
            icon: Icons.flag,
            color: Colors.brown,
            title: "Financial Goal",
            onTap: () {
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const FinancialGoalsScreen())
              ).then((_) {
                if (context.mounted) context.read<FinancialOptimizationBloc>().add(LoadDashboard());
              });
            },
          ),
        ],
      ),
    );
  }

Widget _buildDailyRecommendationCard(BudgetEntity budget) {
    final double safeLimit = budget.dailyRecommendation;
    final double spentToday = budget.spentToday;
    final double progress = budget.progressPercentage;
    
    final double remaining = safeLimit - spentToday;
    
    final bool isOverBudget = remaining < 0;
    final bool isCritical = remaining <= 10.0; 

    final Color statusColor = isOverBudget ? Colors.red : Colors.black;
    final Color chipColor = isOverBudget ? Colors.red[50]! : Colors.green[50]!;
    final Color chipTextColor = isOverBudget ? Colors.red : Colors.green[700]!;
    final Color chipBorderColor = isOverBudget ? Colors.red.withValues(alpha: 0.3) : Colors.green.withValues(alpha: 0.3);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // --- REQUIREMENT WARNING BOX ---
            if (budget.message != null && budget.message!.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber[200]!),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.amber, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        budget.message!,
                        style: TextStyle(color: Colors.amber[900], fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),

            const Text(
              "DAILY RECOMMENDATION",
              style: TextStyle(
                fontSize: 14, 
                fontWeight: FontWeight.bold, 
                letterSpacing: 1.0,
                color: Colors.black54
              ),
            ),
            const SizedBox(height: 15),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  "RM ", 
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: statusColor)
                ),
                Text(
                  safeLimit.toStringAsFixed(2), 
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: statusColor)
                ),
                const Text(" /per day", style: TextStyle(color: Colors.grey)),
              ],
            ),
            
            Text(
              "Spent Today: RM ${spentToday.toStringAsFixed(2)}",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),

            const SizedBox(height: 20),
            
            LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: Colors.grey[200],
              color: isCritical ? Colors.red : Colors.deepPurple,
              minHeight: 12,
              borderRadius: BorderRadius.circular(10),
            ),
            
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${(progress * 100).toInt()}% Used",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey),
                ),
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: chipColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: chipBorderColor),
                  ),
                  child: Text(
                    isOverBudget 
                      ? "Over by RM ${remaining.abs().toStringAsFixed(2)}"
                      : "RM ${remaining.toStringAsFixed(2)} Left",
                    style: TextStyle(
                      fontWeight: FontWeight.bold, 
                      fontSize: 12,
                      color: chipTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildNavButton(BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1), // Used withOpacity for compatibility
          child: Icon(icon, color: color),
        ),
        title: Text(
          title, 
          style: const TextStyle(fontWeight: FontWeight.bold)
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      ),
    );
  }
}