import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../data/models/game_state_model.dart';
import '../../../../data/models/player_model.dart';
import '../../../../data/models/tb_question_model.dart';
import '../../../../core/utils/game_utils.dart';
import '../../../../core/constants/game_constants.dart';
import 'game_event.dart';
import 'game_state.dart';

class GameBloc extends Bloc<GameEvent, GameState> {
  GameBloc() : super(const GameInitial()) {
    on<InitializeGameEvent>(_onInitializeGame);
    on<StartGameEvent>(_onStartGame);
    on<RollDiceEvent>(_onRollDice);
    on<MovePlayerEvent>(_onMovePlayer);
    on<AnswerQuestionEvent>(_onAnswerQuestion);
    on<LoadQuestionEvent>(_onLoadQuestion);
    on<ApplySnakeOrLadderEvent>(_onApplySnakeOrLadder);
    on<UpdatePlayerHealthEvent>(_onUpdatePlayerHealth);
    on<UpdatePlayerScoreEvent>(_onUpdatePlayerScore);
    on<NextTurnEvent>(_onNextTurn);
    on<PauseGameEvent>(_onPauseGame);
    on<ResumeGameEvent>(_onResumeGame);
    on<EndGameEvent>(_onEndGame);
    on<AITurnEvent>(_onAITurn);
    on<ResetGameEvent>(_onResetGame);
  }

  Future<void> _onInitializeGame(
    InitializeGameEvent event,
    Emitter<GameState> emit,
  ) async {
    try {
      emit(const GameLoading(message: 'Initializing game...'));

      // Create players
      final players = <PlayerModel>[];
      for (int i = 0; i < event.numberOfPlayers; i++) {
        players.add(PlayerModel(
          playerId: 'player_$i',
          name: event.playerNames?[i] ?? 'Player ${i + 1}',
          playerIndex: i,
          isAI: event.gameMode == GameConstants.modeAI && i > 0,
        ));
      }

      // Create game state
      final gameState = GameStateModel(
        gameId: 'game_${DateTime.now().millisecondsSinceEpoch}',
        gameMode: event.gameMode,
        status: GameConstants.statusWaiting,
        players: players,
        difficulty: event.difficulty,
        roomCode: event.roomCode,
        startedAt: DateTime.now(),
      );

      emit(GameReady(gameState: gameState));
    } catch (e) {
      emit(GameError(message: 'Failed to initialize game: $e'));
    }
  }

  Future<void> _onStartGame(
    StartGameEvent event,
    Emitter<GameState> emit,
  ) async {
    try {
      if (state is! GameReady) return;

      final currentState = (state as GameReady).gameState;
      final updatedState = currentState.copyWith(
        status: GameConstants.statusInProgress,
        startedAt: DateTime.now(),
      );

      emit(GameInProgress(
        gameState: updatedState,
        isMyTurn: updatedState.currentPlayerIndex == 0,
        currentPlayer: updatedState.currentPlayer,
      ));
    } catch (e) {
      emit(GameError(message: 'Failed to start game: $e'));
    }
  }

  Future<void> _onRollDice(
    RollDiceEvent event,
    Emitter<GameState> emit,
  ) async {
    try {
      final currentState = _getCurrentGameState();
      if (currentState == null) return;

      emit(GameRollingDice(
        gameState: currentState,
        playerId: event.playerId,
      ));

      await Future.delayed(GameConstants.diceRollDuration);

      final diceValue = GameUtils.rollDice();
      final updatedState = currentState.copyWith(
        diceValue: diceValue,
        lastRollTimestamp: DateTime.now(),
      );

      emit(GameDiceRolled(
        gameState: updatedState,
        diceValue: diceValue,
        playerId: event.playerId,
      ));

      // Auto move player
      final player = updatedState.players.firstWhere((p) => p.playerId == event.playerId);
      final newPosition = GameUtils.calculateNewPosition(player.position, diceValue);
      
      add(MovePlayerEvent(
        playerId: event.playerId,
        newPosition: newPosition,
        diceValue: diceValue,
      ));
    } catch (e) {
      emit(GameError(message: 'Failed to roll dice: $e'));
    }
  }

  Future<void> _onMovePlayer(
    MovePlayerEvent event,
    Emitter<GameState> emit,
  ) async {
    try {
      final currentState = _getCurrentGameState();
      if (currentState == null) return;

      final playerIndex = currentState.players.indexWhere((p) => p.playerId == event.playerId);
      final player = currentState.players[playerIndex];

      emit(GamePlayerMoving(
        gameState: currentState,
        playerId: event.playerId,
        fromPosition: player.position,
        toPosition: event.newPosition,
      ));

      await Future.delayed(const Duration(milliseconds: 500));

      // Update player position
      final updatedPlayer = player.copyWith(
        position: event.newPosition,
        totalMoves: player.totalMoves + 1,
      );

      final updatedPlayers = List<PlayerModel>.from(currentState.players);
      updatedPlayers[playerIndex] = updatedPlayer;

      var updatedState = currentState.copyWith(players: updatedPlayers);

      emit(GamePlayerMoved(
        gameState: updatedState,
        playerId: event.playerId,
        newPosition: event.newPosition,
      ));

      // Check for win
      if (GameUtils.hasWon(event.newPosition)) {
        add(EndGameEvent(winnerId: event.playerId, reason: 'Player reached 100'));
        return;
      }

      // Check for snake or ladder
      if (GameUtils.hasSnake(event.newPosition)) {
        final snakeEnd = GameUtils.getSnakeEnd(event.newPosition)!;
        add(ApplySnakeOrLadderEvent(
          playerId: event.playerId,
          fromPosition: event.newPosition,
          toPosition: snakeEnd,
          type: 'snake',
        ));
      } else if (GameUtils.hasLadder(event.newPosition)) {
        final ladderEnd = GameUtils.getLadderEnd(event.newPosition)!;
        add(ApplySnakeOrLadderEvent(
          playerId: event.playerId,
          fromPosition: event.newPosition,
          toPosition: ladderEnd,
          type: 'ladder',
        ));
      } else if (GameUtils.isSpecialCell(event.newPosition)) {
        // Load question for special cell
        final cellType = GameUtils.getSpecialCellType(event.newPosition);
        add(LoadQuestionEvent(
          category: cellType ?? 'general',
          difficulty: updatedState.difficulty,
        ));
      } else {
        // Next turn
        add(const NextTurnEvent());
      }
    } catch (e) {
      emit(GameError(message: 'Failed to move player: $e'));
    }
  }

  Future<void> _onLoadQuestion(
    LoadQuestionEvent event,
    Emitter<GameState> emit,
  ) async {
    try {
      final currentState = _getCurrentGameState();
      if (currentState == null) return;

      emit(const GameLoading(message: 'Loading question...'));

      // TODO: Load question from repository
      // For now, create a dummy question
      final question = TBQuestionModel(
        questionId: 'q_${DateTime.now().millisecondsSinceEpoch}',
        questionText: 'What is the main symptom of TB?',
        questionType: GameConstants.questionTypeMultipleChoice,
        category: event.category,
        difficulty: event.difficulty,
        options: ['Cough', 'Headache', 'Fever', 'Nausea'],
        correctAnswer: 'Cough',
        correctOptionIndex: 0,
        explanation: 'Persistent cough is the main symptom of TB',
      );

      final updatedState = currentState.copyWith(
        currentQuestion: question,
        isQuestionActive: true,
        questionTimerStart: DateTime.now(),
      );

      emit(GameQuestionLoaded(
        gameState: updatedState,
        question: question,
        questionStartTime: DateTime.now(),
      ));
    } catch (e) {
      emit(GameError(message: 'Failed to load question: $e'));
    }
  }

  Future<void> _onAnswerQuestion(
    AnswerQuestionEvent event,
    Emitter<GameState> emit,
  ) async {
    try {
      final currentState = _getCurrentGameState();
      if (currentState == null || currentState.currentQuestion == null) return;

      final question = currentState.currentQuestion!;
      final isCorrect = question.isCorrectAnswer(event.answer);

      final playerIndex = currentState.players.indexWhere((p) => p.playerId == event.playerId);
      final player = currentState.players[playerIndex];

      // Calculate points and health change
      final points = isCorrect
          ? GameUtils.calculatePoints(
              currentState.difficulty,
              event.timeTaken,
              question.timeLimit,
            )
          : GameConstants.pointsWrongAnswer;

      final healthChange = isCorrect
          ? GameUtils.calculateHealthGain(currentState.difficulty)
          : -GameUtils.calculateHealthLoss(currentState.difficulty);

      // Update player
      final updatedPlayer = player.copyWith(
        score: player.score + points,
        health: (player.health + healthChange).clamp(0, 100),
        correctAnswers: isCorrect ? player.correctAnswers + 1 : player.correctAnswers,
        wrongAnswers: !isCorrect ? player.wrongAnswers + 1 : player.wrongAnswers,
      );

      final updatedPlayers = List<PlayerModel>.from(currentState.players);
      updatedPlayers[playerIndex] = updatedPlayer;

      final updatedState = currentState.copyWith(
        players: updatedPlayers,
        isQuestionActive: false,
        currentQuestion: null,
      );

      emit(GameQuestionAnswered(
        gameState: updatedState,
        playerId: event.playerId,
        isCorrect: isCorrect,
        pointsEarned: points,
        healthChange: healthChange,
        explanation: question.explanation,
      ));

      await Future.delayed(const Duration(seconds: 2));

      // Check if player is still alive
      if (updatedPlayer.health <= 0) {
        add(EndGameEvent(winnerId: null, reason: 'Player health depleted'));
        return;
      }

      add(const NextTurnEvent());
    } catch (e) {
      emit(GameError(message: 'Failed to answer question: $e'));
    }
  }

  Future<void> _onApplySnakeOrLadder(
    ApplySnakeOrLadderEvent event,
    Emitter<GameState> emit,
  ) async {
    try {
      final currentState = _getCurrentGameState();
      if (currentState == null) return;

      final playerIndex = currentState.players.indexWhere((p) => p.playerId == event.playerId);
      final player = currentState.players[playerIndex];

      final healthChange = event.type == 'snake'
          ? -GameConstants.healthLossSnakeBite
          : GameConstants.healthGainLadderClimb;

      final updatedPlayer = player.copyWith(
        position: event.toPosition,
        health: (player.health + healthChange).clamp(0, 100),
        laddersClimbed: event.type == 'ladder' ? player.laddersClimbed + 1 : player.laddersClimbed,
        snakesBitten: event.type == 'snake' ? player.snakesBitten + 1 : player.snakesBitten,
      );

      final updatedPlayers = List<PlayerModel>.from(currentState.players);
      updatedPlayers[playerIndex] = updatedPlayer;

      final updatedState = currentState.copyWith(players: updatedPlayers);

      emit(GameSnakeOrLadderApplied(
        gameState: updatedState,
        playerId: event.playerId,
        fromPosition: event.fromPosition,
        toPosition: event.toPosition,
        type: event.type,
      ));

      await Future.delayed(const Duration(seconds: 1));

      // Check for win after ladder
      if (GameUtils.hasWon(event.toPosition)) {
        add(EndGameEvent(winnerId: event.playerId, reason: 'Player reached 100'));
        return;
      }

      add(const NextTurnEvent());
    } catch (e) {
      emit(GameError(message: 'Failed to apply snake/ladder: $e'));
    }
  }

  Future<void> _onUpdatePlayerHealth(
    UpdatePlayerHealthEvent event,
    Emitter<GameState> emit,
  ) async {
    final currentState = _getCurrentGameState();
    if (currentState == null) return;

    final playerIndex = currentState.players.indexWhere((p) => p.playerId == event.playerId);
    final player = currentState.players[playerIndex];

    final updatedPlayer = player.copyWith(
      health: (player.health + event.healthChange).clamp(0, 100),
    );

    final updatedPlayers = List<PlayerModel>.from(currentState.players);
    updatedPlayers[playerIndex] = updatedPlayer;

    final updatedState = currentState.copyWith(players: updatedPlayers);

    emit(GameInProgress(
      gameState: updatedState,
      isMyTurn: updatedState.currentPlayerIndex == 0,
      currentPlayer: updatedState.currentPlayer,
    ));
  }

  Future<void> _onUpdatePlayerScore(
    UpdatePlayerScoreEvent event,
    Emitter<GameState> emit,
  ) async {
    final currentState = _getCurrentGameState();
    if (currentState == null) return;

    final playerIndex = currentState.players.indexWhere((p) => p.playerId == event.playerId);
    final player = currentState.players[playerIndex];

    final updatedPlayer = player.copyWith(
      score: player.score + event.scoreChange,
    );

    final updatedPlayers = List<PlayerModel>.from(currentState.players);
    updatedPlayers[playerIndex] = updatedPlayer;

    final updatedState = currentState.copyWith(players: updatedPlayers);

    emit(GameInProgress(
      gameState: updatedState,
      isMyTurn: updatedState.currentPlayerIndex == 0,
      currentPlayer: updatedState.currentPlayer,
    ));
  }

  Future<void> _onNextTurn(
    NextTurnEvent event,
    Emitter<GameState> emit,
  ) async {
    final currentState = _getCurrentGameState();
    if (currentState == null) return;

    final previousPlayerId = currentState.currentPlayer?.playerId ?? '';
    final nextPlayerIndex = (currentState.currentPlayerIndex + 1) % currentState.players.length;

    final updatedState = currentState.copyWith(
      currentPlayerIndex: nextPlayerIndex,
      round: nextPlayerIndex == 0 ? currentState.round + 1 : currentState.round,
    );

    emit(GameTurnChanged(
      gameState: updatedState,
      previousPlayerId: previousPlayerId,
      currentPlayerId: updatedState.currentPlayer!.playerId,
    ));

    await Future.delayed(const Duration(milliseconds: 500));

    emit(GameInProgress(
      gameState: updatedState,
      isMyTurn: nextPlayerIndex == 0,
      currentPlayer: updatedState.currentPlayer,
    ));

    // AI turn
    if (updatedState.currentPlayer?.isAI == true) {
      await Future.delayed(GameUtils.getAIMoveDelay(updatedState.difficulty));
      add(AITurnEvent(playerId: updatedState.currentPlayer!.playerId));
    }
  }

  Future<void> _onPauseGame(
    PauseGameEvent event,
    Emitter<GameState> emit,
  ) async {
    final currentState = _getCurrentGameState();
    if (currentState == null) return;

    final updatedState = currentState.copyWith(
      isPaused: true,
      pauseReason: event.reason,
    );

    emit(GamePaused(gameState: updatedState, reason: event.reason));
  }

  Future<void> _onResumeGame(
    ResumeGameEvent event,
    Emitter<GameState> emit,
  ) async {
    final currentState = _getCurrentGameState();
    if (currentState == null) return;

    final updatedState = currentState.copyWith(
      isPaused: false,
      pauseReason: null,
    );

    emit(GameResumed(gameState: updatedState));
    emit(GameInProgress(
      gameState: updatedState,
      isMyTurn: updatedState.currentPlayerIndex == 0,
      currentPlayer: updatedState.currentPlayer,
    ));
  }

  Future<void> _onEndGame(
    EndGameEvent event,
    Emitter<GameState> emit,
  ) async {
    final currentState = _getCurrentGameState();
    if (currentState == null) return;

    final winner = event.winnerId != null
        ? currentState.players.firstWhere((p) => p.playerId == event.winnerId)
        : currentState.players.reduce((a, b) => a.score > b.score ? a : b);

    final gameSummary = GameUtils.generateGameSummary(
      finalScore: winner.score,
      correctAnswers: winner.correctAnswers,
      wrongAnswers: winner.wrongAnswers,
      laddersClimbed: winner.laddersClimbed,
      snakesBitten: winner.snakesBitten,
      gameDuration: DateTime.now().difference(currentState.startedAt!),
      won: true,
    );

    final updatedState = currentState.copyWith(
      status: GameConstants.statusCompleted,
      winnerId: winner.playerId,
      completedAt: DateTime.now(),
    );

    emit(GameCompleted(
      gameState: updatedState,
      winner: winner,
      gameSummary: gameSummary,
    ));
  }

  Future<void> _onAITurn(
    AITurnEvent event,
    Emitter<GameState> emit,
  ) async {
    final currentState = _getCurrentGameState();
    if (currentState == null) return;

    emit(GameAITurnInProgress(
      gameState: currentState,
      aiPlayerId: event.playerId,
    ));

    // AI rolls dice
    add(RollDiceEvent(playerId: event.playerId));
  }

  Future<void> _onResetGame(
    ResetGameEvent event,
    Emitter<GameState> emit,
  ) async {
    emit(const GameInitial());
  }

  GameStateModel? _getCurrentGameState() {
    if (state is GameReady) {
      return (state as GameReady).gameState;
    } else if (state is GameInProgress) {
      return (state as GameInProgress).gameState;
    } else if (state is GameRollingDice) {
      return (state as GameRollingDice).gameState;
    } else if (state is GameDiceRolled) {
      return (state as GameDiceRolled).gameState;
    } else if (state is GamePlayerMoving) {
      return (state as GamePlayerMoving).gameState;
    } else if (state is GamePlayerMoved) {
      return (state as GamePlayerMoved).gameState;
    } else if (state is GameQuestionLoaded) {
      return (state as GameQuestionLoaded).gameState;
    } else if (state is GameQuestionAnswered) {
      return (state as GameQuestionAnswered).gameState;
    } else if (state is GameSnakeOrLadderApplied) {
      return (state as GameSnakeOrLadderApplied).gameState;
    } else if (state is GameTurnChanged) {
      return (state as GameTurnChanged).gameState;
    } else if (state is GamePaused) {
      return (state as GamePaused).gameState;
    } else if (state is GameCompleted) {
      return (state as GameCompleted).gameState;
    }
    return null;
  }
}