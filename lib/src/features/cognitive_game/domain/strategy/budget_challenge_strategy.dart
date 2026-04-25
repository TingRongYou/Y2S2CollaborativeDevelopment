import 'dart:async'; // Required for Future.delayed
import 'package:flutter/material.dart';
import 'game_strategy.dart';
import '../entities/budget_scenario.dart';
import '../repositories/game_repository.dart';

class BudgetChallengeStrategy implements GameStrategy {
  // ✅ Inject Repository
  final GameRepository repository;

  BudgetChallengeStrategy(this.repository);

  @override
  String get title => "Budget Challenge";
  @override
  String get gameTypeKey => "budget_challenge";

  List<BudgetScenario> _scenarios = [];

  @override
  Future<void> loadData() async {
    try {
      // 1. Fetch ALL scenarios from Firebase
      _scenarios = await repository.getBudgetScenarios();

      if (_scenarios.isEmpty) {
        print("⚠️ No scenarios in DB, using backup.");
        _scenarios = _getBackupScenarios();
      }
    } catch (e) {
      print("❌ Error loading budget scenarios: $e");
      _scenarios = _getBackupScenarios();
    }

    // Just shuffle the full deck. We do NOT cut it here.
    _scenarios.shuffle();
  }

  // ✅ Backup Data
  List<BudgetScenario> _getBackupScenarios() {
    return [
      BudgetScenario(
        id: '1',
        description:
            "Your phone screen cracked. It works, but looks bad. Repair is RM200. You have RM300 savings.",
        options: [
          "Repair it immediately",
          "Wait until it breaks completely",
          "Buy a brand new phone on credit",
        ],
        correctOptionIndex: 1,
        feedback:
            "Correct! Since it still works, save your money until you have a bigger buffer.",
      ),
      BudgetScenario(
        id: '2',
        description: "You got a RM100 bonus! What do you do?",
        options: [
          "Buy new clothes",
          "Save it in emergency fund",
          "Treat friends to dinner",
        ],
        correctOptionIndex: 1,
        feedback:
            "Smart! Always pay yourself first to build financial security.",
      ),
    ];
  }

  @override
  Widget buildGameView(BuildContext context, Function(int) onGameEnd) {
    return _BudgetGameView(scenarios: _scenarios, onGameEnd: onGameEnd);
  }
}

// =========================================================
// ✅ GAME UI
// =========================================================
class _BudgetGameView extends StatefulWidget {
  final List<BudgetScenario> scenarios; // Holds ALL 15 scenarios
  final Function(int) onGameEnd;

  const _BudgetGameView({required this.scenarios, required this.onGameEnd});

  @override
  State<_BudgetGameView> createState() => _BudgetGameViewState();
}

class _BudgetGameViewState extends State<_BudgetGameView> {
  // ✅ The 5 Scenarios active for THIS round
  List<BudgetScenario> _roundScenarios = [];

  int _currentIndex = 0;
  int _score = 0;
  bool _isGameOver = false;
  bool _isProcessing = false; // Prevent double taps

  @override
  void initState() {
    super.initState();
    _startNewRound();
  }

  // ✅ LOGIC: Pick a fresh set of 5 questions
  void _startNewRound() {
    setState(() {
      // 1. Shuffle the Big List
      widget.scenarios.shuffle();

      // 2. Pick Top 5 (or fewer if DB is small)
      if (widget.scenarios.length > 5) {
        _roundScenarios = widget.scenarios.take(5).toList();
      } else {
        _roundScenarios = List.from(widget.scenarios);
      }

      // 3. Reset State
      _currentIndex = 0;
      _score = 0;
      _isGameOver = false;
      _isProcessing = false;
    });
  }

  void _submitAnswer(int selectedIndex) {
    if (_isGameOver || _isProcessing) return;

    setState(() {
      _isProcessing = true; // Lock buttons
    });

    final scenario = _roundScenarios[_currentIndex];
    final isCorrect = selectedIndex == scenario.correctOptionIndex;

    // Show Feedback
    _showFeedback(isCorrect, scenario.feedback);

    if (isCorrect) {
      _score += 20; // Higher points for budgeting logic
    }

    // Delay to let user read feedback before moving on
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;

      if (_currentIndex < _roundScenarios.length - 1) {
        setState(() {
          _currentIndex++;
          _isProcessing = false; // Unlock
        });
      } else {
        setState(() {
          _isGameOver = true;
          _isProcessing = false;
        });
      }
    });
  }

  void _showFeedback(bool isCorrect, String text) {
    final message = isCorrect ? "✅ Great Choice! $text" : "❌ Not quite. $text";

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 16, color: Colors.white),
        ),
        // ✅ CHANGED: Use shade900 (Dark Red) so the Red X emoji is visible
        backgroundColor: isCorrect ? Colors.green : Colors.red.shade900,
        behavior:
            SnackBarBehavior.floating, // Optional: Makes it float above bottom
        margin: const EdgeInsets.all(10), // Optional: Adds some space
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(milliseconds: 1400),
      ),
    );
  }

  // ✅ Retry now calls StartNewRound
  void _retryGame() {
    _startNewRound();
  }

  Future<bool> _showExitConfirmation() async {
    return await showDialog(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text("Quit Budget Challenge?"),
            content: const Text("You will lose your current progress."),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text("Quit", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ??
        false;
  }

  // -------------------------------------------------------
  // UI BUILDERS
  // -------------------------------------------------------

  Widget _buildScoreScreen() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(30),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.savings, size: 80, color: Colors.green),
            const SizedBox(height: 20),
            const Text(
              "Budget Master!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            // ✅ Score calculation fixed based on Round Length
            Text(
              "Score: $_score / ${_roundScenarios.length * 20}",
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _retryGame,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text("Retry"),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => widget.onGameEnd(_score),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text(
                      "Finish",
                      style: TextStyle(color: Colors.white),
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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _isGameOver,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldQuit = await _showExitConfirmation();
        if (shouldQuit && context.mounted) Navigator.pop(context);
      },
      child: _isGameOver ? _buildScoreScreen() : _buildActiveGame(),
    );
  }

  Widget _buildActiveGame() {
    if (_roundScenarios.isEmpty)
      return const Center(child: Text("No scenarios loaded."));

    final scenario = _roundScenarios[_currentIndex];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Progress Bar
          LinearProgressIndicator(
            value: (_currentIndex + 1) / _roundScenarios.length,
            backgroundColor: Colors.grey.shade300,
            color: Colors.green,
          ),
          const SizedBox(height: 10),

          // ✅ UPDATED: Centered and "of" format
          Text(
            "Scenario ${_currentIndex + 1} of ${_roundScenarios.length}",
            style: const TextStyle(color: Colors.grey, fontSize: 16),
            textAlign: TextAlign.center, // Moves text to the middle
          ),

          const Spacer(),

          // 📝 Scenario Card
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.help_outline, size: 50, color: Colors.green),
                const SizedBox(height: 20),
                Text(
                  scenario.description,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const Spacer(),

          // 🔘 Dynamic Option Buttons (Plan A, B, C)
          ...List.generate(scenario.options.length, (index) {
            // Generate Label (A, B, C...)
            String label = String.fromCharCode(
              65 + index,
            ); // 65 is ASCII for 'A'

            // Define Color based on Plan (Blue, Purple, Orange)
            Color planColor = index == 0
                ? Colors.blue
                : (index == 1 ? Colors.purple : Colors.orange);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  elevation: 2,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                onPressed: _isProcessing ? null : () => _submitAnswer(index),
                child: Row(
                  children: [
                    // Label Circle (Plan A)
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: planColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: planColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),

                    // The Option Text
                    Expanded(
                      child: Text(
                        scenario.options[index],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
