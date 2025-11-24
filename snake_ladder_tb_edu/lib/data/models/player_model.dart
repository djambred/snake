import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'player_model.g.dart';

@JsonSerializable()
class PlayerModel extends Equatable {
  @JsonKey(name: 'player_id')
  final String playerId;
  
  @JsonKey(name: 'user_id')
  final String? userId;
  
  final String name;
  
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  
  final int position;
  
  final int health;
  
  final int score;
  
  @JsonKey(name: 'is_turn')
  final bool isTurn;
  
  @JsonKey(name: 'is_online')
  final bool isOnline;
  
  @JsonKey(name: 'is_ai')
  final bool isAI;
  
  @JsonKey(name: 'player_index')
  final int playerIndex;
  
  @JsonKey(name: 'correct_answers')
  final int correctAnswers;
  
  @JsonKey(name: 'wrong_answers')
  final int wrongAnswers;
  
  @JsonKey(name: 'ladders_climbed')
  final int laddersClimbed;
  
  @JsonKey(name: 'snakes_bitten')
  final int snakesBitten;
  
  @JsonKey(name: 'total_moves')
  final int totalMoves;
  
  @JsonKey(name: 'joined_at')
  final DateTime? joinedAt;
  
  @JsonKey(name: 'last_active')
  final DateTime? lastActive;

  const PlayerModel({
    required this.playerId,
    this.userId,
    required this.name,
    this.avatarUrl,
    this.position = 0,
    this.health = 100,
    this.score = 0,
    this.isTurn = false,
    this.isOnline = true,
    this.isAI = false,
    required this.playerIndex,
    this.correctAnswers = 0,
    this.wrongAnswers = 0,
    this.laddersClimbed = 0,
    this.snakesBitten = 0,
    this.totalMoves = 0,
    this.joinedAt,
    this.lastActive,
  });

  factory PlayerModel.fromJson(Map<String, dynamic> json) =>
      _$PlayerModelFromJson(json);

  Map<String, dynamic> toJson() => _$PlayerModelToJson(this);

  PlayerModel copyWith({
    String? playerId,
    String? userId,
    String? name,
    String? avatarUrl,
    int? position,
    int? health,
    int? score,
    bool? isTurn,
    bool? isOnline,
    bool? isAI,
    int? playerIndex,
    int? correctAnswers,
    int? wrongAnswers,
    int? laddersClimbed,
    int? snakesBitten,
    int? totalMoves,
    DateTime? joinedAt,
    DateTime? lastActive,
  }) {
    return PlayerModel(
      playerId: playerId ?? this.playerId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      position: position ?? this.position,
      health: health ?? this.health,
      score: score ?? this.score,
      isTurn: isTurn ?? this.isTurn,
      isOnline: isOnline ?? this.isOnline,
      isAI: isAI ?? this.isAI,
      playerIndex: playerIndex ?? this.playerIndex,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      wrongAnswers: wrongAnswers ?? this.wrongAnswers,
      laddersClimbed: laddersClimbed ?? this.laddersClimbed,
      snakesBitten: snakesBitten ?? this.snakesBitten,
      totalMoves: totalMoves ?? this.totalMoves,
      joinedAt: joinedAt ?? this.joinedAt,
      lastActive: lastActive ?? this.lastActive,
    );
  }

  // Utility getters
  bool get isAlive => health > 0;
  bool get isWinner => position >= 100;
  bool get isHealthCritical => health <= 25;
  double get healthPercentage => (health / 100).clamp(0.0, 1.0);
  int get totalQuestionsAnswered => correctAnswers + wrongAnswers;
  double get accuracyRate => totalQuestionsAnswered > 0
      ? (correctAnswers / totalQuestionsAnswered) * 100
      : 0.0;

  @override
  List<Object?> get props => [
        playerId,
        userId,
        name,
        avatarUrl,
        position,
        health,
        score,
        isTurn,
        isOnline,
        isAI,
        playerIndex,
        correctAnswers,
        wrongAnswers,
        laddersClimbed,
        snakesBitten,
        totalMoves,
        joinedAt,
        lastActive,
      ];
}