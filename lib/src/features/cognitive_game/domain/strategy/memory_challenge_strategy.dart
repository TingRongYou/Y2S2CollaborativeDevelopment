import 'dart:async';
import 'package:flutter/material.dart';
import 'game_strategy.dart';
import '../entities/memory_item.dart';
import '../repositories/game_repository.dart';

class MemoryChallengeStrategy implements GameStrategy {
  final GameRepository repository;

  MemoryChallengeStrategy(this.repository);

  @override
  String get title => "Memory Challenge";
  @override
  String get gameTypeKey => "memory_challenge";

  List<MemoryItem> _items = [];

  @override
  Future<void> loadData() async {
    try {
      _items = await repository.getMemoryItems();

      if (_items.length < 9) {
        final backup = _getBackupItems();
        _items.addAll(backup.take(9 - _items.length));
      }

      _items.shuffle();
    } catch (e) {
      print("Error loading memory items: $e");
      _items = _getBackupItems();
      _items.shuffle();
    }
  }

  List<MemoryItem> _getBackupItems() {
    return [
      MemoryItem(id: '1', name: 'Apple', icon: '🍎'),
      MemoryItem(id: '2', name: 'Car', icon: '🚗'),
      MemoryItem(id: '3', name: 'Dog', icon: '🐶'),
      MemoryItem(id: '4', name: 'Sun', icon: '☀️'),
      MemoryItem(id: '5', name: 'Book', icon: '📚'),
      MemoryItem(id: '6', name: 'Phone', icon: '📱'),
      MemoryItem(id: '7', name: 'Chair', icon: '🪑'),
      MemoryItem(id: '8', name: 'Pizza', icon: '🍕'),
      MemoryItem(id: '9', name: 'Tree', icon: '🌳'),
    ];
  }

  @override
  Widget buildGameView(BuildContext context, Function(int) onGameEnd) {
    return _MemoryGameView(items: _items, onGameEnd: onGameEnd);
  }
}

// =========================================================
// ✅ GAME UI
// =========================================================
class _MemoryGameView extends StatefulWidget {
  final List<MemoryItem> items;
  final Function(int) onGameEnd;

  const _MemoryGameView({required this.items, required this.onGameEnd});

  @override
  State<_MemoryGameView> createState() => _MemoryGameViewState();
}

class _MemoryGameViewState extends State<_MemoryGameView> {
  List<MemoryItem> _roundItems = [];

  int _phase = 0; // 0 = Memorize, 1 = Recall, 2 = Result
  Timer? _timer;
  int _timeLeft = 60; // 1 Minute

  final TextEditingController _inputController = TextEditingController();
  final List<String> _userAnswers = [];

  @override
  void initState() {
    super.initState();
    _startNewRound();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _inputController.dispose();
    super.dispose();
  }

  void _startNewRound() {
    _timer?.cancel();

    setState(() {
      widget.items.shuffle();

      if (widget.items.length >= 9) {
        _roundItems = widget.items.take(9).toList();
      } else {
        _roundItems = List.from(widget.items);
      }

      _phase = 0;
      _timeLeft = 60;
      _userAnswers.clear();
      _inputController.clear();
    });

    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        _goToRecallPhase();
      }
    });
  }

  void _goToRecallPhase() {
    _timer?.cancel();
    setState(() {
      _phase = 1;
    });
  }

  void _addAnswer() {
    final text = _inputController.text.trim();

    // 1. Check Empty
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please enter text"),
          backgroundColor: Colors.red.shade900,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 1),
        ),
      );
      return;
    }

    // 2. ✅ CHECK MAX LIMIT (New)
    // Since there are only 9 items to remember, we stop them at 9 guesses.
    if (_userAnswers.length >= 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("You can only enter 9 items"),
          backgroundColor: Colors.red.shade900, // Consistent Error Color
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    // 3. Check Duplicate
    final isDuplicate = _userAnswers.any(
      (a) => a.toLowerCase() == text.toLowerCase(),
    );

    if (isDuplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("You already entered '$text'!"),
          backgroundColor: Colors.deepOrange, // Warning Color
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    } else {
      setState(() {
        _userAnswers.add(text);
        _inputController.clear();
      });
    }
  }

  // ✅ NEW FUNCTION: Confirm Deletion
  Future<void> _confirmDelete(int index) async {
    final itemToDelete = _userAnswers[index];

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Remove Item?"),
        content: Text("Are you sure you want to remove '$itemToDelete'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), // Cancel
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true), // Confirm
            child: const Text("Remove", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      setState(() {
        _userAnswers.removeAt(index);
      });
    }
  }

  void _submitGame() {
    setState(() {
      _phase = 2; // Show Results
    });
  }

  void _retryGame() {
    _startNewRound();
  }

  // =======================================================
  // UI BUILDERS
  // =======================================================

  // 1. MEMORIZE SCREEN
  Widget _buildMemorizeScreen() {
    final minutes = (_timeLeft / 60).floor().toString().padLeft(2, '0');
    final seconds = (_timeLeft % 60).toString().padLeft(2, '0');

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  "$minutes:$seconds",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Memorize these 9 items!",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: GridView.builder(
              itemCount: _roundItems.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                final item = _roundItems[index];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(item.icon, style: const TextStyle(fontSize: 40)),
                      const SizedBox(height: 8),
                      Text(
                        item.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: _goToRecallPhase,
              child: const Text(
                "I'm Ready!",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 2. RECALL SCREEN
  Widget _buildRecallScreen() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "What do you remember?",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          const Text(
            "Enter item names below:",
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),

          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "Items Entered: ${_userAnswers.length}",
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inputController,
                  decoration: InputDecoration(
                    hintText: "Type item name...",
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onSubmitted: (_) => _addAnswer(),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filled(
                onPressed: _addAnswer,
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(backgroundColor: Colors.green),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Expanded(
            child: _userAnswers.isEmpty
                ? Center(
                    child: Text(
                      "No items added yet.",
                      style: TextStyle(color: Colors.grey.shade400),
                    ),
                  )
                : ListView.builder(
                    itemCount: _userAnswers.length,
                    itemBuilder: (context, index) {
                      return Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.check_circle_outline,
                            color: Colors.blue,
                          ),
                          title: Text(_userAnswers[index]),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            // ✅ UPDATED: Call Confirm Delete
                            onPressed: () => _confirmDelete(index),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: _submitGame,
              child: const Text(
                "Submit Answers",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 3. RESULT SCREEN
  Widget _buildResultScreen() {
    int score = 0;
    List<MemoryItem> correctItems = [];
    List<MemoryItem> missedItems = [];
    List<String> incorrectAnswers = [];

    for (var item in _roundItems) {
      bool found = _userAnswers.any(
        (ans) => ans.toLowerCase() == item.name.toLowerCase(),
      );
      if (found) {
        score += 10;
        correctItems.add(item);
      } else {
        missedItems.add(item);
      }
    }

    for (var answer in _userAnswers) {
      bool isValid = _roundItems.any(
        (item) => item.name.toLowerCase() == answer.toLowerCase(),
      );
      if (!isValid) {
        incorrectAnswers.add(answer);
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Icon(Icons.emoji_events, size: 80, color: Colors.orange),
          const SizedBox(height: 10),
          const Text(
            "Memory Check",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            "Score: $score / ${_roundItems.length * 10}",
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),

          const SizedBox(height: 30),

          if (correctItems.isNotEmpty) ...[
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "✅ You Remembered:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: correctItems
                  .map(
                    (item) => Chip(
                      avatar: Text(item.icon),
                      label: Text(item.name),
                      backgroundColor: Colors.green.shade100,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
          ],

          if (missedItems.isNotEmpty) ...[
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "⚠️ You Forgot:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: missedItems
                  .map(
                    (item) => Chip(
                      avatar: Text(item.icon),
                      label: Text(item.name),
                      backgroundColor: Colors.orange.shade100,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
          ],

          if (incorrectAnswers.isNotEmpty) ...[
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "❌ Incorrect Guesses:",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: incorrectAnswers
                  .map(
                    (ans) => Chip(
                      avatar: const Text("❌"),
                      label: Text(ans),
                      backgroundColor: Colors.red.shade100,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
          ],

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: _retryGame,
                  child: const Text("Retry"),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: () => widget.onGameEnd(score),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _phase == 2,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldQuit = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text("Quit Game?"),
            content: const Text("You will lose your progress."),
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
        );
        if (shouldQuit == true && context.mounted) Navigator.pop(context);
      },
      child: _phase == 0
          ? _buildMemorizeScreen()
          : _phase == 1
          ? _buildRecallScreen()
          : _buildResultScreen(),
    );
  }
}
