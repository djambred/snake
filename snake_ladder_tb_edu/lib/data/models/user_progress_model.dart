import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_progress_model.g.dart';

@JsonSerializable()
class UserProgressModel extends Equatable {
  @JsonKey(name: 'user_id')
  final String userId;
  
  @JsonKey(name: 'total_games_played')
  final int totalGamesPlayed;
  
  @JsonKey(name: 'total_games_won')
  final int totalGamesWon;
  
  @JsonKey(name: 'total_games_lost')
  final int totalGamesLost;
  
  @JsonKey(name: 'win_rate')
  final double winRate;
  
  @JsonKey(name: 'total_score')
  final int totalScore;
  
  @JsonKey(name: 'highest_score')
  final int highestScore;
  
  @JsonKey(name: 'average_score')
  final double averageScore;
  
  @JsonKey(name: 'total_questions_answered')
  final int totalQuestionsAnswered;
  
  @JsonKey(name: 'correct_answers')
  final int correctAnswers;
  
  @JsonKey(name: 'wrong_answers')
  final int wrongAnswers;
  
  @JsonKey(name: 'accuracy_rate')
  final double accuracyRate;
  
  @JsonKey(name: 'total_ladders_climbed')
  final int totalLaddersClimbed;
  
  @JsonKey(name: 'total_snakes_bitten')
  final int totalSnakesBitten;
  
  @JsonKey(name: 'total_playtime')
  final Duration totalPlaytime;
  
  @JsonKey(name: 'current_streak')
  final int currentStreak;
  
  @JsonKey(name: 'longest_streak')
  final int longestStreak;
  
  @JsonKey(name: 'level')
  final int level;
  
  @JsonKey(name: 'experience_points')
  final int experiencePoints;
  
  @JsonKey(name: 'next_level_xp')
  final int nextLevelXP;
  
  @JsonKey(name: 'global_rank')
  final int? globalRank;
  
  @JsonKey(name: 'achievements')
  final List<AchievementModel> achievements;
  
  @JsonKey(name: 'badges')
  final List<String> badges;
  
  @JsonKey(name: 'favorite_category')
  final String? favoriteCategory;
  
  @JsonKey(name: 'category_stats')
  final Map<String, CategoryStatsModel>? categoryStats;
  
  @JsonKey(name: 'last_played')
  final DateTime? lastPlayed;
  
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  const UserProgressModel({
    required this.userId,
    this.totalGamesPlayed = 0,
    this.totalGamesWon = 0,
    this.totalGamesLost = 0,
    this.winRate = 0.0,
    this.totalScore = 0,
    this.highestScore = 0,
    this.averageScore = 0.0,
    this.totalQuestionsAnswered = 0,
    this.correctAnswers = 0,
    this.wrongAnswers = 0,
    this.accuracyRate = 0.0,
    this.totalLaddersClimbed = 0,
    this.totalSnakesBitten = 0,
    this.totalPlaytime = Duration.zero,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.level = 1,
    this.experiencePoints = 0,
    this.nextLevelXP = 100,
    this.globalRank,
    this.achievements = const [],
    this.badges = const [],
    this.favoriteCategory,
    this.categoryStats,
    this.lastPlayed,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProgressModel.fromJson(Map<String, dynamic> json) =>
      _$UserProgressModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserProgressModelToJson(this);

  UserProgressModel copyWith({
    String? userId,
    int? totalGamesPlayed,
    int? totalGamesWon,
    int? totalGamesLost,
    double? winRate,
    int? totalScore,
    int? highestScore,
    double? averageScore,
    int? totalQuestionsAnswered,
    int? correctAnswers,
    int? wrongAnswers,
    double? accuracyRate,
    int? totalLaddersClimbed,
    int? totalSnakesBitten,
    Duration? totalPlaytime,
    int? currentStreak,
    int? longestStreak,
    int? level,
    int? experiencePoints,
    int? nextLevelXP,
    int? globalRank,
    List<AchievementModel>? achievements,
    List<String>? badges,
    String? favoriteCategory,
    Map<String, CategoryStatsModel>? categoryStats,
    DateTime? lastPlayed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProgressModel(
      userId: userId ?? this.userId,
      totalGamesPlayed: totalGamesPlayed ?? this.totalGamesPlayed,
      totalGamesWon: totalGamesWon ?? this.totalGamesWon,
      totalGamesLost: totalGamesLost ?? this.totalGamesLost,
      winRate: winRate ?? this.winRate,
      totalScore: totalScore ?? this.totalScore,
      highestScore: highestScore ?? this.highestScore,
      averageScore: averageScore ?? this.averageScore,
      totalQuestionsAnswered:
          totalQuestionsAnswered ?? this.totalQuestionsAnswered,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      wrongAnswers: wrongAnswers ?? this.wrongAnswers,
      accuracyRate: accuracyRate ?? this.accuracyRate,
      totalLaddersClimbed: totalLaddersClimbed ?? this.totalLaddersClimbed,
      totalSnakesBitten: totalSnakesBitten ?? this.totalSnakesBitten,
      totalPlaytime: totalPlaytime ?? this.totalPlaytime,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      level: level ?? this.level,
      experiencePoints: experiencePoints ?? this.experiencePoints,
      nextLevelXP: nextLevelXP ?? this.nextLevelXP,
      globalRank: globalRank ?? this.globalRank,
      achievements: achievements ?? this.achievements,
      badges: badges ?? this.badges,
      favoriteCategory: favoriteCategory ?? this.favoriteCategory,
      categoryStats: categoryStats ?? this.categoryStats,
      lastPlayed: lastPlayed ?? this.lastPlayed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Utility getters
  double get levelProgress => experiencePoints / nextLevelXP;
  bool get hasPlayed => totalGamesPlayed > 0;
  bool get isExpert => level >= 10;
  int get unlockedAchievementsCount =>
      achievements.where((a) => a.isUnlocked).length;

  @override
  List<Object?> get props => [
        userId,
        totalGamesPlayed,
        totalGamesWon,
        totalGamesLost,
        winRate,
        totalScore,
        highestScore,
        averageScore,
        totalQuestionsAnswered,
        correctAnswers,
        wrongAnswers,
        accuracyRate,
        totalLaddersClimbed,
        totalSnakesBitten,
        totalPlaytime,
        currentStreak,
        longestStreak,
        level,
        experiencePoints,
        nextLevelXP,
        globalRank,
        achievements,
        badges,
        favoriteCategory,
        categoryStats,
        lastPlayed,
        createdAt,
        updatedAt,
      ];
}

@JsonSerializable()
class AchievementModel extends Equatable {
  @JsonKey(name: 'achievement_id')
  final String achievementId;
  
  final String name;
  final String description;
  
  @JsonKey(name: 'icon_url')
  final String? iconUrl;
  
  final int points;
  
  @JsonKey(name: 'is_unlocked')
  final bool isUnlocked;
  
  @JsonKey(name: 'unlocked_at')
  final DateTime? unlockedAt;
  
  @JsonKey(name: 'progress_current')
  final int? progressCurrent;
  
  @JsonKey(name: 'progress_required')
  final int? progressRequired;
  
  final String category;
  final String? rarity; // 'common', 'rare', 'epic', 'legendary'

  const AchievementModel({
    required this.achievementId,
    required this.name,
    required this.description,
    this.iconUrl,
    required this.points,
    this.isUnlocked = false,
    this.unlockedAt,
    this.progressCurrent,
    this.progressRequired,
    required this.category,
    this.rarity,
  });

  factory AchievementModel.fromJson(Map<String, dynamic> json) =>
      _$AchievementModelFromJson(json);

  Map<String, dynamic> toJson() => _$AchievementModelToJson(this);

  double? get progressPercentage => progressRequired != null &&
          progressCurrent != null
      ? (progressCurrent! / progressRequired!) * 100
      : null;

  @override
  List<Object?> get props => [
        achievementId,
        name,
        description,
        iconUrl,
        points,
        isUnlocked,
        unlockedAt,
        progressCurrent,
        progressRequired,
        category,
        rarity,
      ];
}

@JsonSerializable()
class CategoryStatsModel extends Equatable {
  final String category;
  
  @JsonKey(name: 'questions_answered')
  final int questionsAnswered;
  
  @JsonKey(name: 'correct_answers')
  final int correctAnswers;
  
  @JsonKey(name: 'accuracy_rate')
  final double accuracyRate;
  
  @JsonKey(name: 'average_time')
  final double averageTime;

  const CategoryStatsModel({
    required this.category,
    this.questionsAnswered = 0,
    this.correctAnswers = 0,
    this.accuracyRate = 0.0,
    this.averageTime = 0.0,
  });

  factory CategoryStatsModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryStatsModelFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryStatsModelToJson(this);

  @override
  List<Object?> get props => [
        category,
        questionsAnswered,
        correctAnswers,
        accuracyRate,
        averageTime,
      ];
}