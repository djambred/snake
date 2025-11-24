import 'package:equatable/equatable.dart';
import '../../../../data/models/game_state_model.dart';
import '../../../../data/models/player_model.dart';
import '../../../../data/models/tb_question_model.dart';

abstract class GameState extends Equatable {
  const GameState();

  @override
  List<Object?> get props => [];
}

// Initial State
class GameInitial extends GameState {
  const GameInitial();
}

// Loading State
class GameLoading extends GameState {
  final String? message;

  const GameLoading({this.message});

  @override
  List<Object?> get props => [message];
}

// Game Ready (Initialized but not started)
class GameReady extends GameState {
  final GameStateModel gameState;

  const GameReady({required this.gameState});

  @override
  List<Object?> get props => [gameState];
}

// Game In Progress
class GameInProgress extends GameState {
  final GameStateModel gameState;
  final bool isMyTurn;
  final PlayerModel? currentPlayer;

  const GameInProgress({
    required this.gameState,
    required this.isMyTurn,
    this.currentPlayer,
  });

  @override
  List<Object?> get props => [gameState, isMyTurn, currentPlayer];
}

// Rolling Dice
class GameRollingDice extends GameState {
  final GameStateModel gameState;
  final String playerId;

  const GameRollingDice({
    required this.gameState,
    required this.playerId,
  });

  @override
  List<Object?> get props => [gameState, playerId];
}

// Dice Rolled
class GameDiceRolled extends GameState {
  final GameStateModel gameState;
  final int diceValue;
  final String playerId;

  const GameDiceRolled({
    required this.gameState,
    required this.diceValue,
    required this.playerId,
  });

  @override
  List<Object?> get props => [gameState, diceValue, playerId];
}

// Player Moving
class GamePlayerMoving extends GameState {
  final GameStateModel gameState;
  final String playerId;
  final int fromPosition;
  final int toPosition;

  const GamePlayerMoving({
    required this.gameState,
    required this.playerId,
    required this.fromPosition,
    required this.toPosition,
  });

  @override
  List<Object?> get props => [gameState, playerId, fromPosition, toPosition];
}

// Player Moved
class GamePlayerMoved extends GameState {
  final GameStateModel gameState;
  final String playerId;
  final int newPosition;

  const GamePlayerMoved({
    required this.gameState,
    required this.playerId,
    required this.newPosition,
  });

  @override
  List<Object?> get props => [gameState, playerId, newPosition];
}

// Question Loaded
class GameQuestionLoaded extends GameState {
  final GameStateModel gameState;
  final TBQuestionModel question;
  final DateTime questionStartTime;

  const GameQuestionLoaded({
    required this.gameState,
    required this.question,
    required this.questionStartTime,
  });

  @override
  List<Object?> get props => [gameState, question, questionStartTime];
}

// Question Answered
class GameQuestionAnswered extends GameState {
  final GameStateModel gameState;
  final String playerId;
  final bool isCorrect;
  final int pointsEarned;
  final int healthChange;
  final String? explanation;

  const GameQuestionAnswered({
    required this.gameState,
    required this.playerId,
    required this.isCorrect,
    required this.pointsEarned,
    required this.healthChange,
    this.explanation,
  });

  @override
  List<Object?> get props => [
        gameState,
        playerId,
        isCorrect,
        pointsEarned,
        healthChange,
        explanation,
      ];
}

// Snake or Ladder Applied
class GameSnakeOrLadderApplied extends GameState {
  final GameStateModel gameState;
  final String playerId;
  final int fromPosition;
  final int toPosition;
  final String type; // 'snake' or 'ladder'

  const GameSnakeOrLadderApplied({
    required this.gameState,
    required this.playerId,
    required this.fromPosition,
    required this.toPosition,
    required this.type,
  });

  @override
  List<Object?> get props => [
        gameState,
        playerId,
        fromPosition,
        toPosition,
        type,
      ];
}

// Turn Changed
class GameTurnChanged extends GameState {
  final GameStateModel gameState;
  final String previousPlayerId;
  final String currentPlayerId;

  const GameTurnChanged({
    required this.gameState,
    required this.previousPlayerId,
    required this.currentPlayerId,
  });

  @override
  List<Object?> get props => [
        gameState,
        previousPlayerId,
        currentPlayerId,
      ];
}

// Game Paused
class GamePaused extends GameState {
  final GameStateModel gameState;
  final String reason;

  const GamePaused({
    required this.gameState,
    required this.reason,
  });

  @override
  List<Object?> get props => [gameState, reason];
}

// Game Resumed
class GameResumed extends GameState {
  final GameStateModel gameState;

  const GameResumed({required this.gameState});

  @override
  List<Object?> get props => [gameState];
}

// Game Completed
class GameCompleted extends GameState {
  final GameStateModel gameState;
  final PlayerModel winner;
  final Map<String, dynamic> gameSummary;

  const GameCompleted({
    required this.gameState,
    required this.winner,
    required this.gameSummary,
  });

  @override
  List<Object?> get props => [gameState, winner, gameSummary];
}

// Player Joined (Multiplayer)
class GamePlayerJoined extends GameState {
  final GameStateModel gameState;
  final PlayerModel player;

  const GamePlayerJoined({
    required this.gameState,
    required this.player,
  });

  @override
  List<Object?> get props => [gameState, player];
}

// Player Left (Multiplayer)
class GamePlayerLeft extends GameState {
  final GameStateModel gameState;
  final String playerId;

  const GamePlayerLeft({
    required this.gameState,
    required this.playerId,
  });

  @override
  List<Object?> get props => [gameState, playerId];
}

// Connection Lost
class GameConnectionLost extends GameState {
  final GameStateModel gameState;
  final String message;

  const GameConnectionLost({
    required this.gameState,
    required this.message,
  });

  @override
  List<Object?> get props => [gameState, message];
}

// Connection Restored
class GameConnectionRestored extends GameState {
  final GameStateModel gameState;

  const GameConnectionRestored({required this.gameState});

  @override
  List<Object?> get props => [gameState];
}

// AI Turn In Progress
class GameAITurnInProgress extends GameState {
  final GameStateModel gameState;
  final String aiPlayerId;

  const GameAITurnInProgress({
    required this.gameState,
    required this.aiPlayerId,
  });

  @override
  List<Object?> get props => [gameState, aiPlayerId];
}

// Game Saved
class GameSaved extends GameState {
  final GameStateModel gameState;
  final String message;

  const GameSaved({
    required this.gameState,
    required this.message,
  });

  @override
  List<Object?> get props => [gameState, message];
}

// Game Loaded
class GameLoaded extends GameState {
  final GameStateModel gameState;

  const GameLoaded({required this.gameState});

  @override
  List<Object?> get props => [gameState];
}

// Game Error
class GameError extends GameState {
  final String message;
  final String? errorCode;
  final GameStateModel? gameState;

  const GameError({
    required this.message,
    this.errorCode,
    this.gameState,
  });

  @override
  List<Object?> get props => [message, errorCode, gameState];
}

// Waiting for Players (Multiplayer)
class GameWaitingForPlayers extends GameState {
  final GameStateModel gameState;
  final int currentPlayerCount;
  final int requiredPlayerCount;

  const GameWaitingForPlayers({
    required this.gameState,
    required this.currentPlayerCount,
    required this.requiredPlayerCount,
  });

  @override
  List<Object?> get props => [
        gameState,
        currentPlayerCount,
        requiredPlayerCount,
      ];
}