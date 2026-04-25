import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ✅ CORE IMPORTS
import 'package:finguard/src/features/user/presentation/state/user_bloc.dart';
import 'package:finguard/src/features/user/presentation/state/user_state.dart';
import 'package:finguard/src/features/cognitive_game/presentation/bloc/game_bloc.dart';
import 'package:finguard/src/features/cognitive_game/presentation/bloc/game_event.dart';
import 'package:finguard/src/features/cognitive_game/presentation/pages/active_game_page.dart';
import 'package:finguard/src/features/cognitive_game/domain/strategy/game_strategy.dart';

// ✅ STRATEGY IMPORTS
import 'package:finguard/src/features/cognitive_game/domain/strategy/currency_exchange_strategy.dart';
import 'package:finguard/src/features/cognitive_game/domain/strategy/need_want_strategy.dart';
import 'package:finguard/src/features/cognitive_game/domain/strategy/memory_challenge_strategy.dart';
import 'package:finguard/src/features/cognitive_game/domain/strategy/budget_challenge_strategy.dart';

class CognitiveHubPage extends StatefulWidget {
  const CognitiveHubPage({super.key});

  @override
  State<CognitiveHubPage> createState() => _CognitiveHubPageState();
}

class _CognitiveHubPageState extends State<CognitiveHubPage> {
  @override
  void initState() {
    super.initState();
    // Load history in background
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      context.read<GameBloc>().add(LoadGameHistory(userState.user.userId));
    }
  }

  void _openGame(BuildContext context, GameStrategy strategy) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ActiveGamePage(strategy: strategy)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ 1. GET THE REPOSITORY
    final gameRepository = context.read<GameBloc>().repository;

    return Scaffold(
      backgroundColor: const Color(0xFFF3E5F5),
      appBar: AppBar(
        title: const Text("Cognitive Training"),
        backgroundColor: Colors.transparent,
        // ✅ No actions property here anymore
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Select a Game",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              "Sharpen your financial mind!",
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),

            // ✅ GAME LIST
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  // 1. Currency Exchange
                  _GameCard(
                    title: "Currency Exchange Simulator",
                    subtitle: "Learn currency values",
                    icon: Icons.currency_exchange,
                    color: Colors.orange,
                    // ✅ FIXED: Passing repository
                    onTap: () => _openGame(
                      context,
                      CurrencyExchangeStrategy(gameRepository),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 2. Need vs Want
                  _GameCard(
                    title: "Need vs Want Game",
                    subtitle: "Master spending choices",
                    icon: Icons.thumbs_up_down,
                    color: Colors.blue,
                    // ✅ FIXED: Now correctly passing 'gameRepository'
                    onTap: () =>
                        _openGame(context, NeedWantStrategy(gameRepository)),
                  ),
                  const SizedBox(height: 16),

                  // 3. Memory Challenge
                  _GameCard(
                    title: "Memory Challenge Game",
                    subtitle: "Boost focus & recall",
                    icon: Icons.psychology,
                    color: Colors.purple,
                    // ✅ FIXED: Passing 'gameRepository'
                    onTap: () => _openGame(
                      context,
                      MemoryChallengeStrategy(gameRepository),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. Budget Challenge
                  _GameCard(
                    title: "Budget Challenge Mini Game",
                    subtitle: "Pick the best plan",
                    icon: Icons.pie_chart,
                    color: Colors.green,
                    // ✅ PASS THE REPOSITORY
                    onTap: () => _openGame(
                      context,
                      BudgetChallengeStrategy(gameRepository),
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

class _GameCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _GameCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
