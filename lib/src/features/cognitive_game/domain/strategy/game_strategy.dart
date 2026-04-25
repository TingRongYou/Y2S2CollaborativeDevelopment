import 'package:flutter/material.dart';

abstract class GameStrategy {
  String get title;
  String get gameTypeKey; // "currency", "need_want", "memory", "budget"

  /// Initializes data (fetches from Repo)
  Future<void> loadData();

  /// Builds the ENTIRE game UI for the ActiveGamePage body
  Widget buildGameView(BuildContext context, Function(int score) onGameEnd);
}
