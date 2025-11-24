import 'dart:math';
import '../constants/game_constants.dart';

class GameUtils {
  static final Random _random = Random();
  
  // Roll dice
  static int rollDice() {
    return _random.nextInt(GameConstants.maxDiceValue) + GameConstants.minDiceValue;
  }
  
  // Calculate new position after dice roll
  static int calculateNewPosition(int currentPosition, int diceValue) {
    int newPosition = currentPosition + diceValue;
    
    // Cannot go beyond winning position
    if (newPosition > GameConstants.winPosition) {
      return currentPosition;
    }
    
    return newPosition;
  }
  
  // Check if position has a snake
  static bool hasSnake(int position) {
    return GameConstants.snakes.containsKey(position);
  }
  
  // Check if position has a ladder
  static bool hasLadder(int position) {
    return GameConstants.ladders.containsKey(position);
  }
  
  // Get snake end position
  static int? getSnakeEnd(int position) {
    return GameConstants.snakes[position];
  }
  
  // Get ladder end position
  static int? getLadderEnd(int position) {
    return GameConstants.ladders[position];
  }
  
  // Apply snake or ladder
  static int applySnakeOrLadder(int position) {
    if (hasSnake(position)) {
      return getSnakeEnd(position)!;
    } else if (hasLadder(position)) {
      return getLadderEnd(position)!;
    }
    return position;
  }
  
  // Check if position is a special cell
  static bool isSpecialCell(int position) {
    return GameConstants.infectionCells.contains(position) ||
        GameConstants.treatmentCells.contains(position) ||
        GameConstants.preventionCells.contains(position);
  }
  
  // Get special cell type
  static String? getSpecialCellType(int position) {
    if (GameConstants.infectionCells.contains(position)) {
      return 'infection';
    } else if (GameConstants.treatmentCells.contains(position)) {
      return 'treatment';
    } else if (GameConstants.preventionCells.contains(position)) {
      return 'prevention';
    }
    return null;
  }
  
  // Check if player has won
  static bool hasWon(int position) {
    return position >= GameConstants.winPosition;
  }
  
  // Calculate board coordinates from position
  static Map<String, int> getCoordinatesFromPosition(int position) {
    if (position == 0) {
      return {'row': 0, 'col': 0};
    }
    
    int row = (GameConstants.boardRows - 1) - ((position - 1) ~/ GameConstants.boardColumns);
    int col;
    
    // Zigzag pattern
    if (row % 2 == (GameConstants.boardRows - 1) % 2) {
      col = (position - 1) % GameConstants.boardColumns;
    } else {
      col = (GameConstants.boardColumns - 1) - ((position - 1) % GameConstants.boardColumns);
    }
    
    return {'row': row, 'col': col};
  }
  
  // Calculate position from board coordinates
  static int getPositionFromCoordinates(int row, int col) {
    int actualRow = (GameConstants.boardRows - 1) - row;
    int position;
    
    if (actualRow % 2 == 0) {
      position = actualRow * GameConstants.boardColumns + col + 1;
    } else {
      position = actualRow * GameConstants.boardColumns + (GameConstants.boardColumns - col);
    }
    
    return position;
  }
  
  // Calculate health change for correct answer
  static int calculateHealthGain(String difficulty) {
    switch (difficulty) {
      case GameConstants.difficultyEasy:
        return GameConstants.healthGainCorrectAnswer;
      case GameConstants.difficultyMedium:
        return GameConstants.healthGainCorrectAnswer + 2;
      case GameConstants.difficultyHard:
        return GameConstants.healthGainCorrectAnswer + 5;
      default:
        return GameConstants.healthGainCorrectAnswer;
    }
  }
  
  // Calculate health loss for wrong answer
  static int calculateHealthLoss(String difficulty) {
    switch (difficulty) {
      case GameConstants.difficultyEasy:
        return GameConstants.healthLossIncorrectAnswer;
      case GameConstants.difficultyMedium:
        return GameConstants.healthLossIncorrectAnswer + 3;
      case GameConstants.difficultyHard:
        return GameConstants.healthLossIncorrectAnswer + 5;
      default:
        return GameConstants.healthLossIncorrectAnswer;
    }
  }
  
  // Calculate points for correct answer
  static int calculatePoints(String difficulty, int timeTaken, int timeLimit) {
    int basePoints = GameConstants.pointsCorrectAnswer;
    
    // Difficulty multiplier
    double difficultyMultiplier = 1.0;
    switch (difficulty) {
      case GameConstants.difficultyEasy:
        difficultyMultiplier = 1.0;
        break;
      case GameConstants.difficultyMedium:
        difficultyMultiplier = 1.5;
        break;
      case GameConstants.difficultyHard:
        difficultyMultiplier = 2.0;
        break;
    }
    
    // Time bonus (faster answers get more points)
    double timeBonus = 1.0;
    if (timeTaken <= timeLimit ~/ 3) {
      timeBonus = 1.5;
    } else if (timeTaken <= timeLimit ~/ 2) {
      timeBonus = 1.25;
    }
    
    return (basePoints * difficultyMultiplier * timeBonus).round();
  }
  
  // Calculate experience points
  static int calculateXP(int score, bool won, String difficulty) {
    int xp = score;
    
    if (won) {
      xp += GameConstants.pointsGameWin;
    }
    
    // Difficulty bonus
    switch (difficulty) {
      case GameConstants.difficultyMedium:
        xp = (xp * 1.25).round();
        break;
      case GameConstants.difficultyHard:
        xp = (xp * 1.5).round();
        break;
    }
    
    return xp;
  }
  
  // Calculate level from XP
  static int calculateLevel(int xp) {
    // Simple level calculation: level = sqrt(xp / 100)
    return (sqrt(xp / 100)).floor() + 1;
  }
  
  // Calculate XP needed for next level
  static int calculateXPForNextLevel(int currentLevel) {
    // XP needed = (level^2) * 100
    return pow(currentLevel, 2).toInt() * 100;
  }
  
  // Get AI move delay based on difficulty
  static Duration getAIMoveDelay(String difficulty) {
    switch (difficulty) {
      case GameConstants.difficultyEasy:
        return const Duration(seconds: 2);
      case GameConstants.difficultyMedium:
        return const Duration(milliseconds: 1500);
      case GameConstants.difficultyHard:
        return const Duration(seconds: 1);
      default:
        return const Duration(seconds: 2);
    }
  }
  
  // Get AI answer correctness probability based on difficulty
  static double getAICorrectnessProbability(String difficulty) {
    switch (difficulty) {
      case GameConstants.difficultyEasy:
        return 0.5; // 50% chance
      case GameConstants.difficultyMedium:
        return 0.7; // 70% chance
      case GameConstants.difficultyHard:
        return 0.9; // 90% chance
      default:
        return 0.7;
    }
  }
  
  // Check if AI should answer correctly
  static bool shouldAIAnswerCorrectly(String difficulty) {
    double probability = getAICorrectnessProbability(difficulty);
    return _random.nextDouble() < probability;
  }
  
  // Get random wrong option index
  static int getRandomWrongOptionIndex(int correctIndex, int totalOptions) {
    List<int> wrongIndices = List.generate(totalOptions, (i) => i)
      ..removeAt(correctIndex);
    return wrongIndices[_random.nextInt(wrongIndices.length)];
  }
  
  // Calculate game duration bonus
  static int calculateGameDurationBonus(Duration duration) {
    // Bonus for completing game quickly
    if (duration.inMinutes < 5) {
      return GameConstants.pointsQuickWin;
    } else if (duration.inMinutes < 10) {
      return GameConstants.pointsQuickWin ~/ 2;
    }
    return 0;
  }
  
  // Generate game summary
  static Map<String, dynamic> generateGameSummary({
    required int finalScore,
    required int correctAnswers,
    required int wrongAnswers,
    required int laddersClimbed,
    required int snakesBitten,
    required Duration gameDuration,
    required bool won,
  }) {
    return {
      'final_score': finalScore,
      'correct_answers': correctAnswers,
      'wrong_answers': wrongAnswers,
      'accuracy_rate': correctAnswers + wrongAnswers > 0
          ? (correctAnswers / (correctAnswers + wrongAnswers) * 100)
          : 0.0,
      'ladders_climbed': laddersClimbed,
      'snakes_bitten': snakesBitten,
      'game_duration': gameDuration.inSeconds,
      'won': won,
      'duration_bonus': calculateGameDurationBonus(gameDuration),
    };
  }
  
  // Validate move
  static bool isValidMove(int currentPosition, int newPosition) {
    if (newPosition < 0 || newPosition > GameConstants.boardSize) {
      return false;
    }
    
    int difference = newPosition - currentPosition;
    return difference >= GameConstants.minDiceValue &&
        difference <= GameConstants.maxDiceValue;
  }
}