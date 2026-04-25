import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finguard/src/features/user/presentation/state/user_bloc.dart';
import 'package:finguard/src/features/user/presentation/state/user_state.dart';
import 'package:finguard/src/features/cognitive_game/domain/strategy/game_strategy.dart';
import 'package:finguard/src/features/cognitive_game/presentation/bloc/game_bloc.dart';
import 'package:finguard/src/features/cognitive_game/presentation/bloc/game_event.dart';

class ActiveGamePage extends StatefulWidget {
  final GameStrategy strategy;

  const ActiveGamePage({super.key, required this.strategy});

  @override
  State<ActiveGamePage> createState() => _ActiveGamePageState();
}

class _ActiveGamePageState extends State<ActiveGamePage> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  Future<void> _initGame() async {
    await widget.strategy
        .loadData(); // Strategy fetches its own data (Need/Want, Currency, etc.)
    if (mounted) setState(() => _loading = false);
  }

  void _onGameEnd(int score) {
    // 1. Save Score
    final userState = context.read<UserBloc>().state;
    if (userState is UserLoaded) {
      context.read<GameBloc>().add(
        SaveGameResult(
          userId: userState.user.userId,
          gameType: widget.strategy.gameTypeKey,
          score: score,
        ),
      );
    }

    // 2. Show Result Dialog (if not already handled by strategy UI)
    // For Currency Simulator, score might be 0 or irrelevant, so we check type
    if (widget.strategy.gameTypeKey != 'currency_simulator') {
      Navigator.pop(context); // Go back to hub
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.strategy.title)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : widget.strategy.buildGameView(context, _onGameEnd),
    );
  }
}
