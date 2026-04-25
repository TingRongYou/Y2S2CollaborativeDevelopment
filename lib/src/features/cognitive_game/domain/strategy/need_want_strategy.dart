import 'package:flutter/material.dart';
import 'game_strategy.dart';
import '../entities/game_item.dart';
import '../repositories/game_repository.dart';

class NeedWantStrategy implements GameStrategy {
  // ✅ Inject Repository
  final GameRepository repository;

  NeedWantStrategy(this.repository);

  @override
  String get title => "Need vs Want";
  @override
  String get gameTypeKey => "need_vs_want";

  List<GameItem> _items = [];

  @override
  Future<void> loadData() async {
    try {
      // 1. Fetch ALL items from Firebase
      _items = await repository.getNeedWantItems();

      if (_items.isEmpty) {
        print("⚠️ FIREBASE EMPTY: Using Backup Items");
        _items = _getBackupItems();
      } else {
        print("✅ LOADED ${_items.length} ITEMS FROM FIREBASE");
      }
    } catch (e) {
      print("❌ ERROR loading items: $e");
      _items = _getBackupItems();
    }

    // We shuffle here just to be safe, but we DO NOT cut the list to 5 here.
    // We pass the FULL LIST to the view.
    _items.shuffle();
  }

  // ✅ Backup Data (In case DB fails)
  List<GameItem> _getBackupItems() {
    return [
      GameItem(id: '1', name: 'Medicine', category: 'Need', icon: '💊'),
      GameItem(id: '2', name: 'Video Games', category: 'Want', icon: '🎮'),
      GameItem(id: '3', name: 'Water', category: 'Need', icon: '💧'),
      GameItem(id: '4', name: 'Designer Bag', category: 'Want', icon: '👜'),
      GameItem(id: '5', name: 'Electricity', category: 'Need', icon: '⚡'),
    ];
  }

  @override
  Widget buildGameView(BuildContext context, Function(int) onGameEnd) {
    return _NeedWantGameView(items: _items, onGameEnd: onGameEnd);
  }
}

// =========================================================
// ✅ GAME UI WIDGET (With Random 5 Logic)
// =========================================================
class _NeedWantGameView extends StatefulWidget {
  final List<GameItem> items; // Contains ALL 20+ items
  final Function(int) onGameEnd;

  const _NeedWantGameView({required this.items, required this.onGameEnd});

  @override
  State<_NeedWantGameView> createState() => _NeedWantGameViewState();
}

class _NeedWantGameViewState extends State<_NeedWantGameView> {
  // ✅ This list holds only the 5 items for the CURRENT round
  List<GameItem> _roundItems = [];

  int _currentIndex = 0;
  int _score = 0;
  bool _isGameOver = false;

  @override
  void initState() {
    super.initState();
    _startNewRound(); // Initialize the first round
  }

  // ✅ LOGIC: Pick a fresh set of 5 questions
  void _startNewRound() {
    setState(() {
      // 1. Shuffle the MAIN big list of items
      widget.items.shuffle();

      // 2. Take the first 5 items (or less if DB is small)
      if (widget.items.length > 5) {
        _roundItems = widget.items.take(5).toList();
      } else {
        _roundItems = List.from(widget.items);
      }

      // 3. Reset Game State
      _currentIndex = 0;
      _score = 0;
      _isGameOver = false;
    });
  }

  // ✅ 1. Retry Logic calls startNewRound
  void _retryGame() {
    _startNewRound();
  }

  // ✅ 2. Answer Submission Logic
  void _submitAnswer(String answer) {
    if (_isGameOver) return;

    // USE _roundItems (the 5 active ones), NOT widget.items
    final currentItem = _roundItems[_currentIndex];

    // Check match (Case insensitive)
    final isCorrect =
        currentItem.category.toLowerCase() == answer.toLowerCase();

    if (isCorrect) {
      _score += 10;
      _showFeedback(
        context,
        true,
        "Correct! ${currentItem.name} is a ${currentItem.category}.",
      );
    } else {
      _showFeedback(
        context,
        false,
        "Oops! ${currentItem.name} is actually a ${currentItem.category}.",
      );
    }

    if (_currentIndex < _roundItems.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      // End Game
      setState(() {
        _isGameOver = true;
      });
    }
  }

  void _showFeedback(BuildContext context, bool isCorrect, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 16, color: Colors.white),
        ),
        // Dark Red for error, Green for success
        backgroundColor: isCorrect ? Colors.green : Colors.red.shade900,
        behavior: SnackBarBehavior.floating, // ✅ Floating
        margin: const EdgeInsets.all(10), // ✅ Margins
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ), // ✅ Rounded
        duration: const Duration(milliseconds: 800),
      ),
    );
  }

  // ✅ 3. Exit Confirmation Dialog
  Future<bool> _showExitConfirmation() async {
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Quit Game?"),
            content: const Text("You will lose your current progress."),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false), // Stay
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true), // Quit
                child: const Text("Quit", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ??
        false;
  }

  // ✅ 4. Score Screen Widget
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
            const Icon(
              Icons.emoji_events,
              size: 80,
              color: Colors.orange,
            ), // Trophy
            const SizedBox(height: 20),
            const Text(
              "Game Complete!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "You scored",
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
            Text(
              "$_score / ${_roundItems.length * 10}", // Use roundItems length
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 30),

            // Button Row
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      side: const BorderSide(color: Colors.blue),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _retryGame,
                    child: const Text(
                      "Retry",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => widget.onGameEnd(_score),
                    child: const Text(
                      "Finish",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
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
    // ✅ 5. Intercept Back Button
    return PopScope(
      canPop: _isGameOver, // Only allow exit if game is over
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldQuit = await _showExitConfirmation();
        if (shouldQuit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: _buildGameContent(),
    );
  }

  // Helper to separate logic from PopScope wrapper
  Widget _buildGameContent() {
    if (_isGameOver) return _buildScoreScreen();

    // Check if round items are ready
    if (_roundItems.isEmpty)
      return const Center(child: Text("No items loaded."));

    final item = _roundItems[_currentIndex];

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Progress Bar based on Round Length (5)
          LinearProgressIndicator(
            value: (_currentIndex + 1) / _roundItems.length,
            backgroundColor: Colors.grey.shade300,
            color: Colors.blue,
          ),
          const SizedBox(height: 10),
          Text(
            "Item ${_currentIndex + 1} of ${_roundItems.length}",
            style: const TextStyle(color: Colors.grey),
          ),

          const Spacer(),

          // Card
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                // Icon (supports Emoji or Text)
                Text(item.icon, style: const TextStyle(fontSize: 80)),
                const SizedBox(height: 20),
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const Spacer(),

          // Answer Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () => _submitAnswer("Need"),
                  child: const Text(
                    "NEED",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () => _submitAnswer("Want"),
                  child: const Text(
                    "WANT",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
