class AppConstants {
  // App Info
  static const String appName = 'TB Education Game';
  static const String appVersion = '1.0.0';
  
  // API Configuration
  static const String baseUrl = 'http://localhost:8000';
  static const String apiVersion = 'v1';
  static const String apiBaseUrl = '$baseUrl/api/$apiVersion';
  static const String wsUrl = 'ws://localhost:8000/ws';
  
  // Storage Keys
  static const String keyAuthToken = 'auth_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserId = 'user_id';
  static const String keyUserData = 'user_data';
  static const String keyGameProgress = 'game_progress';
  static const String keySettings = 'settings';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 800);
  
  // Routes
  static const String routeSplash = '/';
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeDashboard = '/dashboard';
  static const String routeGameHome = '/game';
  static const String routeGameBoard = '/game/board';
  static const String routeEducation = '/education';
  static const String routeProfile = '/profile';
  static const String routeLeaderboard = '/leaderboard';
  static const String routeMultiplayerLobby = '/multiplayer/lobby';
  
  // Hive Box Names
  static const String userBox = 'user_box';
  static const String gameBox = 'game_box';
  static const String settingsBox = 'settings_box';
  
  // Error Messages
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorNetwork = 'Network error. Please check your connection.';
  static const String errorTimeout = 'Request timeout. Please try again.';
  static const String errorUnauthorized = 'Session expired. Please login again.';
  static const String errorNotFound = 'Resource not found.';
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 30;
  
  // Game Settings
  static const int maxPlayers = 4;
  static const int minPlayers = 1;
  static const double tokenSize = 40.0;
  static const double boardCellSize = 50.0;
  
  // Image Paths
  static const String imagePath = 'assets/images';
  static const String iconPath = '$imagePath/icons';
  static const String gamePath = '$imagePath/game';
  static const String educationPath = '$imagePath/education';
  static const String animationPath = 'assets/animations';
  static const String soundPath = 'assets/sounds';
}

class APIEndpoints {
  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String profile = '/auth/profile';
  
  // Users
  static const String users = '/users';
  static const String userById = '/users/{id}';
  static const String updateProfile = '/users/profile';
  
  // Games
  static const String games = '/games';
  static const String createGame = '/games/create';
  static const String gameById = '/games/{id}';
  static const String joinGame = '/games/{id}/join';
  static const String startGame = '/games/{id}/start';
  static const String rollDice = '/games/{id}/roll';
  static const String answerQuestion = '/games/{id}/answer';
  static const String endGame = '/games/{id}/end';
  
  // Multiplayer
  static const String lobbies = '/multiplayer/lobbies';
  static const String createLobby = '/multiplayer/lobbies/create';
  static const String joinLobby = '/multiplayer/lobbies/{id}/join';
  static const String leaveLobby = '/multiplayer/lobbies/{id}/leave';
  static const String lobbyStatus = '/multiplayer/lobbies/{id}';
  
  // Education
  static const String tbQuestions = '/education/questions';
  static const String preventionTips = '/education/prevention';
  static const String symptoms = '/education/symptoms';
  static const String tbInfo = '/education/info';
  static const String quizzes = '/education/quizzes';
  
  // Leaderboard
  static const String leaderboard = '/leaderboard';
  static const String leaderboardGlobal = '/leaderboard/global';
  static const String leaderboardFriends = '/leaderboard/friends';
  static const String userRank = '/leaderboard/rank/{userId}';
  
  // Progress
  static const String userProgress = '/users/{id}/progress';
  static const String statistics = '/users/{id}/statistics';
  static const String achievements = '/users/{id}/achievements';
}