import '../../domain/entities/game_session.dart';

abstract class GameState {}

class GameInitial extends GameState {}

class GameLoading extends GameState {}

class GameHistoryLoaded extends GameState {
  final List<GameSession> sessions;
  GameHistoryLoaded(this.sessions);
}

class GameError extends GameState {
  final String message;
  GameError(this.message);
}
