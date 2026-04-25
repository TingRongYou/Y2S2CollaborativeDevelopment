abstract class GameEvent {}

class LoadGameHistory extends GameEvent {
  final String userId;
  LoadGameHistory(this.userId);
}

class SaveGameResult extends GameEvent {
  final String userId;
  final String gameType;
  final int score;

  SaveGameResult({
    required this.userId,
    required this.gameType,
    required this.score,
  });
}
