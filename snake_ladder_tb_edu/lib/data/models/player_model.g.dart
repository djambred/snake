// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlayerModel _$PlayerModelFromJson(Map<String, dynamic> json) => PlayerModel(
      playerId: json['player_id'] as String,
      userId: json['user_id'] as String?,
      name: json['name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      position: (json['position'] as num?)?.toInt() ?? 0,
      health: (json['health'] as num?)?.toInt() ?? 100,
      score: (json['score'] as num?)?.toInt() ?? 0,
      isTurn: json['is_turn'] as bool? ?? false,
      isOnline: json['is_online'] as bool? ?? true,
      isAI: json['is_ai'] as bool? ?? false,
      playerIndex: (json['player_index'] as num).toInt(),
      correctAnswers: (json['correct_answers'] as num?)?.toInt() ?? 0,
      wrongAnswers: (json['wrong_answers'] as num?)?.toInt() ?? 0,
      laddersClimbed: (json['ladders_climbed'] as num?)?.toInt() ?? 0,
      snakesBitten: (json['snakes_bitten'] as num?)?.toInt() ?? 0,
      totalMoves: (json['total_moves'] as num?)?.toInt() ?? 0,
      joinedAt: json['joined_at'] == null
          ? null
          : DateTime.parse(json['joined_at'] as String),
      lastActive: json['last_active'] == null
          ? null
          : DateTime.parse(json['last_active'] as String),
    );

Map<String, dynamic> _$PlayerModelToJson(PlayerModel instance) =>
    <String, dynamic>{
      'player_id': instance.playerId,
      'user_id': instance.userId,
      'name': instance.name,
      'avatar_url': instance.avatarUrl,
      'position': instance.position,
      'health': instance.health,
      'score': instance.score,
      'is_turn': instance.isTurn,
      'is_online': instance.isOnline,
      'is_ai': instance.isAI,
      'player_index': instance.playerIndex,
      'correct_answers': instance.correctAnswers,
      'wrong_answers': instance.wrongAnswers,
      'ladders_climbed': instance.laddersClimbed,
      'snakes_bitten': instance.snakesBitten,
      'total_moves': instance.totalMoves,
      'joined_at': instance.joinedAt?.toIso8601String(),
      'last_active': instance.lastActive?.toIso8601String(),
    };
