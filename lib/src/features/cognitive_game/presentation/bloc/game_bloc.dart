import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/game_session.dart';
import '../../domain/repositories/game_repository.dart';
import 'game_event.dart';
import 'game_state.dart';

class GameBloc extends Bloc<GameEvent, GameState> {
  final GameRepository repository;

  GameBloc(this.repository) : super(GameInitial()) {
    on<LoadGameHistory>(_onLoadHistory);
    on<SaveGameResult>(_onSaveResult);
  }

  Future<void> _onLoadHistory(
    LoadGameHistory event,
    Emitter<GameState> emit,
  ) async {
    emit(GameLoading());
    await emit.forEach(
      repository.streamUserGameHistory(event.userId),
      onData: (sessions) => GameHistoryLoaded(sessions),
      onError: (e, _) => GameError(e.toString()),
    );
  }

  Future<void> _onSaveResult(
    SaveGameResult event,
    Emitter<GameState> emit,
  ) async {
    try {
      final session = GameSession(
        id: '', // Firestore generates this
        userId: event.userId,
        gameType: event.gameType,
        score: event.score,
        playedAt: DateTime.now(),
      );
      await repository.saveGameSession(session);
    } catch (e) {
      emit(GameError("Failed to save score"));
    }
  }
}
