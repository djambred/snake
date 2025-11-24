import 'package:equatable/equatable.dart';

abstract class GameEvent extends Equatable {
  const GameEvent();

  @override
  List<Object?> get props => [];
}

// Initialize Game
class InitializeGameEvent extends GameEvent {
  final String gameMode;
  final String difficulty;
  final int numberOfPlayers;
  final List<String>? playerNames;
  final String? roomCode;

  const InitializeGameEvent({
    required this.gameMode,
    required this.difficulty,
    required this.numberOfPlayers,
    this.playerNames,
    this.roomCode,
  });

  @override
  List<Object?> get props => [
        gameMode,
        difficulty,
        numberOfPlayers,
        playerNames,
        roomCode,
      ];
}

// Start Game
class StartGameEvent extends GameEvent {
  const StartGameEvent();
}

// Roll Dice
class RollDiceEvent extends GameEvent {
  final String playerId;

  const RollDiceEvent({required this.playerId});

  @override
  List<Object?> get props => [playerId];
}

// Move Player
class MovePlayerEvent extends GameEvent {
  final String playerId;
  final int newPosition;
  final int diceValue;

  const MovePlayerEvent({
    required this.playerId,
    required this.newPosition,
    required this.diceValue,
  });

  @override
  List<Object?> get props => [playerId, newPosition, diceValue];
}

// Answer Question
class AnswerQuestionEvent extends GameEvent {
  final String playerId;
  final String questionId;
  final String answer;
  final int? selectedOptionIndex;
  final int timeTaken;

  const AnswerQuestionEvent({
    required this.playerId,
    required this.questionId,
    required this.answer,
    this.selectedOptionIndex,
    required this.timeTaken,
  });

  @override
  List<Object?> get props => [
        playerId,
        questionId,
        answer,
        selectedOptionIndex,
        timeTaken,
      ];
}

// Load Question
class LoadQuestionEvent extends GameEvent {
  final String category;
  final String difficulty;

  const LoadQuestionEvent({
    required this.category,
    required this.difficulty,
  });

  @override
  List<Object?> get props => [category, difficulty];
}

// Apply Snake or Ladder
class ApplySnakeOrLadderEvent extends GameEvent {
  final String playerId;
  final int fromPosition;
  final int toPosition;
  final String type; // 'snake' or 'ladder'

  const ApplySnakeOrLadderEvent({
    required this.playerId,
    required this.fromPosition,
    required this.toPosition,
    required this.type,
  });

  @override
  List<Object?> get props => [playerId, fromPosition, toPosition, type];
}

// Update Player Health
class UpdatePlayerHealthEvent extends GameEvent {
  final String playerId;
  final int healthChange;
  final String reason;

  const UpdatePlayerHealthEvent({
    required this.playerId,
    required this.healthChange,
    required this.reason,
  });

  @override
  List<Object?> get props => [playerId, healthChange, reason];
}

// Update Player Score
class UpdatePlayerScoreEvent extends GameEvent {
  final String playerId;
  final int scoreChange;

  const UpdatePlayerScoreEvent({
    required this.playerId,
    required this.scoreChange,
  });

  @override
  List<Object?> get props => [playerId, scoreChange];
}

// Next Turn
class NextTurnEvent extends GameEvent {
  const NextTurnEvent();
}

// Pause Game
class PauseGameEvent extends GameEvent {
  final String reason;

  const PauseGameEvent({required this.reason});

  @override
  List<Object?> get props => [reason];
}

// Resume Game
class ResumeGameEvent extends GameEvent {
  const ResumeGameEvent();
}

// End Game
class EndGameEvent extends GameEvent {
  final String? winnerId;
  final String reason;

  const EndGameEvent({
    this.winnerId,
    required this.reason,
  });

  @override
  List<Object?> get props => [winnerId, reason];
}

// Join Multiplayer Game
class JoinMultiplayerGameEvent extends GameEvent {
  final String roomCode;
  final String playerName;

  const JoinMultiplayerGameEvent({
    required this.roomCode,
    required this.playerName,
  });

  @override
  List<Object?> get props => [roomCode, playerName];
}

// Leave Multiplayer Game
class LeaveMultiplayerGameEvent extends GameEvent {
  final String playerId;

  const LeaveMultiplayerGameEvent({required this.playerId});

  @override
  List<Object?> get props => [playerId];
}

// Player Connected (WebSocket)
class PlayerConnectedEvent extends GameEvent {
  final String playerId;
  final Map<String, dynamic> playerData;

  const PlayerConnectedEvent({
    required this.playerId,
    required this.playerData,
  });

  @override
  List<Object?> get props => [playerId, playerData];
}

// Player Disconnected (WebSocket)
class PlayerDisconnectedEvent extends GameEvent {
  final String playerId;

  const PlayerDisconnectedEvent({required this.playerId});

  @override
  List<Object?> get props => [playerId];
}

// Sync Game State (WebSocket)
class SyncGameStateEvent extends GameEvent {
  final Map<String, dynamic> gameStateData;

  const SyncGameStateEvent({required this.gameStateData});

  @override
  List<Object?> get props => [gameStateData];
}

// AI Turn
class AITurnEvent extends GameEvent {
  final String playerId;

  const AITurnEvent({required this.playerId});

  @override
  List<Object?> get props => [playerId];
}

// Reset Game
class ResetGameEvent extends GameEvent {
  const ResetGameEvent();
}

// Load Saved Game
class LoadSavedGameEvent extends GameEvent {
  final String gameId;

  const LoadSavedGameEvent({required this.gameId});

  @override
  List<Object?> get props => [gameId];
}

// Save Game
class SaveGameEvent extends GameEvent {
  const SaveGameEvent();
}

// Update Game Settings
class UpdateGameSettingsEvent extends GameEvent {
  final Map<String, dynamic> settings;

  const UpdateGameSettingsEvent({required this.settings});

  @override
  List<Object?> get props => [settings];
}