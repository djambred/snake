// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_progress_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserProgressModel _$UserProgressModelFromJson(Map<String, dynamic> json) =>
    UserProgressModel(
      userId: json['user_id'] as String,
      totalGamesPlayed: (json['total_games_played'] as num?)?.toInt() ?? 0,
      totalGamesWon: (json['total_games_won'] as num?)?.toInt() ?? 0,
      totalGamesLost: (json['total_games_lost'] as num?)?.toInt() ?? 0,
      winRate: (json['win_rate'] as num?)?.toDouble() ?? 0.0,
      totalScore: (json['total_score'] as num?)?.toInt() ?? 0,
      highestScore: (json['highest_score'] as num?)?.toInt() ?? 0,
      averageScore: (json['average_score'] as num?)?.toDouble() ?? 0.0,
      totalQuestionsAnswered:
          (json['total_questions_answered'] as num?)?.toInt() ?? 0,
      correctAnswers: (json['correct_answers'] as num?)?.toInt() ?? 0,
      wrongAnswers: (json['wrong_answers'] as num?)?.toInt() ?? 0,
      accuracyRate: (json['accuracy_rate'] as num?)?.toDouble() ?? 0.0,
      totalLaddersClimbed:
          (json['total_ladders_climbed'] as num?)?.toInt() ?? 0,
      totalSnakesBitten: (json['total_snakes_bitten'] as num?)?.toInt() ?? 0,
      totalPlaytime: json['total_playtime'] == null
          ? Duration.zero
          : Duration(microseconds: (json['total_playtime'] as num).toInt()),
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      experiencePoints: (json['experience_points'] as num?)?.toInt() ?? 0,
      nextLevelXP: (json['next_level_xp'] as num?)?.toInt() ?? 100,
      globalRank: (json['global_rank'] as num?)?.toInt(),
      achievements: (json['achievements'] as List<dynamic>?)
              ?.map((e) => AchievementModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      badges: (json['badges'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      favoriteCategory: json['favorite_category'] as String?,
      categoryStats: (json['category_stats'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry(k, CategoryStatsModel.fromJson(e as Map<String, dynamic>)),
      ),
      lastPlayed: json['last_played'] == null
          ? null
          : DateTime.parse(json['last_played'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$UserProgressModelToJson(UserProgressModel instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'total_games_played': instance.totalGamesPlayed,
      'total_games_won': instance.totalGamesWon,
      'total_games_lost': instance.totalGamesLost,
      'win_rate': instance.winRate,
      'total_score': instance.totalScore,
      'highest_score': instance.highestScore,
      'average_score': instance.averageScore,
      'total_questions_answered': instance.totalQuestionsAnswered,
      'correct_answers': instance.correctAnswers,
      'wrong_answers': instance.wrongAnswers,
      'accuracy_rate': instance.accuracyRate,
      'total_ladders_climbed': instance.totalLaddersClimbed,
      'total_snakes_bitten': instance.totalSnakesBitten,
      'total_playtime': instance.totalPlaytime.inMicroseconds,
      'current_streak': instance.currentStreak,
      'longest_streak': instance.longestStreak,
      'level': instance.level,
      'experience_points': instance.experiencePoints,
      'next_level_xp': instance.nextLevelXP,
      'global_rank': instance.globalRank,
      'achievements': instance.achievements,
      'badges': instance.badges,
      'favorite_category': instance.favoriteCategory,
      'category_stats': instance.categoryStats,
      'last_played': instance.lastPlayed?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };

AchievementModel _$AchievementModelFromJson(Map<String, dynamic> json) =>
    AchievementModel(
      achievementId: json['achievement_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      iconUrl: json['icon_url'] as String?,
      points: (json['points'] as num).toInt(),
      isUnlocked: json['is_unlocked'] as bool? ?? false,
      unlockedAt: json['unlocked_at'] == null
          ? null
          : DateTime.parse(json['unlocked_at'] as String),
      progressCurrent: (json['progress_current'] as num?)?.toInt(),
      progressRequired: (json['progress_required'] as num?)?.toInt(),
      category: json['category'] as String,
      rarity: json['rarity'] as String?,
    );

Map<String, dynamic> _$AchievementModelToJson(AchievementModel instance) =>
    <String, dynamic>{
      'achievement_id': instance.achievementId,
      'name': instance.name,
      'description': instance.description,
      'icon_url': instance.iconUrl,
      'points': instance.points,
      'is_unlocked': instance.isUnlocked,
      'unlocked_at': instance.unlockedAt?.toIso8601String(),
      'progress_current': instance.progressCurrent,
      'progress_required': instance.progressRequired,
      'category': instance.category,
      'rarity': instance.rarity,
    };

CategoryStatsModel _$CategoryStatsModelFromJson(Map<String, dynamic> json) =>
    CategoryStatsModel(
      category: json['category'] as String,
      questionsAnswered: (json['questions_answered'] as num?)?.toInt() ?? 0,
      correctAnswers: (json['correct_answers'] as num?)?.toInt() ?? 0,
      accuracyRate: (json['accuracy_rate'] as num?)?.toDouble() ?? 0.0,
      averageTime: (json['average_time'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$CategoryStatsModelToJson(CategoryStatsModel instance) =>
    <String, dynamic>{
      'category': instance.category,
      'questions_answered': instance.questionsAnswered,
      'correct_answers': instance.correctAnswers,
      'accuracy_rate': instance.accuracyRate,
      'average_time': instance.averageTime,
    };
