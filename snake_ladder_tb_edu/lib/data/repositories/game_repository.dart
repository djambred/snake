import '../datasources/api_client.dart';
import '../models/game_state_model.dart';
import '../models/tb_question_model.dart';
import '../../core/constants/app_constants.dart';

class GameRepository {
  final ApiClient _apiClient;

  GameRepository(this._apiClient);

  // Create a new game
  Future<GameStateModel> createGame({
    required String gameMode,
    required String difficulty,
    required int numberOfPlayers,
    String? roomCode,
  }) async {
    try {
      final response = await _apiClient.post(
        APIEndpoints.createGame,
        data: {
          'game_mode': gameMode,
          'difficulty': difficulty,
          'number_of_players': numberOfPlayers,
          'room_code': roomCode,
        },
      );

      return GameStateModel.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to create game: $e');
    }
  }

  // Get game by ID
  Future<GameStateModel> getGame(String gameId) async {
    try {
      final response = await _apiClient.get(
        APIEndpoints.gameById.replaceAll('{id}', gameId),
      );

      return GameStateModel.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to get game: $e');
    }
  }

  // Join a game
  Future<GameStateModel> joinGame(String gameId, String playerName) async {
    try {
      final response = await _apiClient.post(
        APIEndpoints.joinGame.replaceAll('{id}', gameId),
        data: {
          'player_name': playerName,
        },
      );

      return GameStateModel.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to join game: $e');
    }
  }

  // Start game
  Future<GameStateModel> startGame(String gameId) async {
    try {
      final response = await _apiClient.post(
        APIEndpoints.startGame.replaceAll('{id}', gameId),
      );

      return GameStateModel.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to start game: $e');
    }
  }

  // Roll dice
  Future<Map<String, dynamic>> rollDice(String gameId) async {
    try {
      final response = await _apiClient.post(
        APIEndpoints.rollDice.replaceAll('{id}', gameId),
      );

      return response.data['data'];
    } catch (e) {
      throw Exception('Failed to roll dice: $e');
    }
  }

  // Answer question
  Future<Map<String, dynamic>> answerQuestion({
    required String gameId,
    required String questionId,
    required String answer,
    required int timeTaken,
  }) async {
    try {
      final response = await _apiClient.post(
        APIEndpoints.answerQuestion.replaceAll('{id}', gameId),
        data: {
          'question_id': questionId,
          'answer': answer,
          'time_taken': timeTaken,
        },
      );

      return response.data['data'];
    } catch (e) {
      throw Exception('Failed to answer question: $e');
    }
  }

  // End game
  Future<GameStateModel> endGame(String gameId) async {
    try {
      final response = await _apiClient.post(
        APIEndpoints.endGame.replaceAll('{id}', gameId),
      );

      return GameStateModel.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to end game: $e');
    }
  }

  // Get question
  Future<TBQuestionModel> getQuestion({
    required String category,
    required String difficulty,
  }) async {
    try {
      final response = await _apiClient.get(
        APIEndpoints.tbQuestions,
        queryParameters: {
          'category': category,
          'difficulty': difficulty,
        },
      );

      return TBQuestionModel.fromJson(response.data['data']);
    } catch (e) {
      throw Exception('Failed to get question: $e');
    }
  }

  // Get all games
  Future<List<GameStateModel>> getAllGames({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _apiClient.get(
        APIEndpoints.games,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      final List<dynamic> gamesJson = response.data['data'];
      return gamesJson.map((json) => GameStateModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get games: $e');
    }
  }

  // Save game progress
  Future<void> saveGameProgress(String gameId, Map<String, dynamic> progress) async {
    try {
      await _apiClient.post(
        '/games/$gameId/progress',
        data: progress,
      );
    } catch (e) {
      throw Exception('Failed to save game progress: $e');
    }
  }

  // Get game statistics
  Future<Map<String, dynamic>> getGameStatistics(String gameId) async {
    try {
      final response = await _apiClient.get(
        '/games/$gameId/statistics',
      );

      return response.data['data'];
    } catch (e) {
      throw Exception('Failed to get game statistics: $e');
    }
  }
}