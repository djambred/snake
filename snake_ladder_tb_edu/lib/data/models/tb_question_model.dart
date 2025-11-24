import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'tb_question_model.g.dart';

@JsonSerializable()
class TBQuestionModel extends Equatable {
  @JsonKey(name: 'question_id')
  final String questionId;
  
  @JsonKey(name: 'question_text')
  final String questionText;
  
  @JsonKey(name: 'question_type')
  final String questionType; // 'multiple_choice', 'true_false', 'fill_blank'
  
  final String category; // 'symptoms', 'prevention', 'treatment', etc.
  
  final String difficulty; // 'easy', 'medium', 'hard'
  
  final List<String> options;
  
  @JsonKey(name: 'correct_answer')
  final String correctAnswer;
  
  @JsonKey(name: 'correct_option_index')
  final int? correctOptionIndex;
  
  final String? explanation;
  
  @JsonKey(name: 'explanation_url')
  final String? explanationUrl;
  
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  
  final int points;
  
  @JsonKey(name: 'time_limit')
  final int timeLimit; // in seconds
  
  final List<String>? tags;
  
  @JsonKey(name: 'source_reference')
  final String? sourceReference;
  
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  
  @JsonKey(name: 'times_asked')
  final int timesAsked;
  
  @JsonKey(name: 'times_correct')
  final int timesCorrect;
  
  @JsonKey(name: 'times_wrong')
  final int timesWrong;

  const TBQuestionModel({
    required this.questionId,
    required this.questionText,
    required this.questionType,
    required this.category,
    required this.difficulty,
    required this.options,
    required this.correctAnswer,
    this.correctOptionIndex,
    this.explanation,
    this.explanationUrl,
    this.imageUrl,
    this.points = 10,
    this.timeLimit = 30,
    this.tags,
    this.sourceReference,
    this.createdAt,
    this.updatedAt,
    this.timesAsked = 0,
    this.timesCorrect = 0,
    this.timesWrong = 0,
  });

  factory TBQuestionModel.fromJson(Map<String, dynamic> json) =>
      _$TBQuestionModelFromJson(json);

  Map<String, dynamic> toJson() => _$TBQuestionModelToJson(this);

  TBQuestionModel copyWith({
    String? questionId,
    String? questionText,
    String? questionType,
    String? category,
    String? difficulty,
    List<String>? options,
    String? correctAnswer,
    int? correctOptionIndex,
    String? explanation,
    String? explanationUrl,
    String? imageUrl,
    int? points,
    int? timeLimit,
    List<String>? tags,
    String? sourceReference,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? timesAsked,
    int? timesCorrect,
    int? timesWrong,
  }) {
    return TBQuestionModel(
      questionId: questionId ?? this.questionId,
      questionText: questionText ?? this.questionText,
      questionType: questionType ?? this.questionType,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      correctOptionIndex: correctOptionIndex ?? this.correctOptionIndex,
      explanation: explanation ?? this.explanation,
      explanationUrl: explanationUrl ?? this.explanationUrl,
      imageUrl: imageUrl ?? this.imageUrl,
      points: points ?? this.points,
      timeLimit: timeLimit ?? this.timeLimit,
      tags: tags ?? this.tags,
      sourceReference: sourceReference ?? this.sourceReference,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      timesAsked: timesAsked ?? this.timesAsked,
      timesCorrect: timesCorrect ?? this.timesCorrect,
      timesWrong: timesWrong ?? this.timesWrong,
    );
  }

  // Utility getters
  bool get isMultipleChoice => questionType == 'multiple_choice';
  bool get isTrueFalse => questionType == 'true_false';
  bool get isFillBlank => questionType == 'fill_blank';
  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
  bool get hasExplanation => explanation != null && explanation!.isNotEmpty;
  
  double get correctAnswerRate => timesAsked > 0
      ? (timesCorrect / timesAsked) * 100
      : 0.0;
  
  bool get isEasy => difficulty == 'easy';
  bool get isMedium => difficulty == 'medium';
  bool get isHard => difficulty == 'hard';

  bool isCorrectAnswer(String answer) {
    return answer.trim().toLowerCase() == correctAnswer.trim().toLowerCase();
  }

  bool isCorrectOptionIndex(int index) {
    return correctOptionIndex != null && index == correctOptionIndex;
  }

  @override
  List<Object?> get props => [
        questionId,
        questionText,
        questionType,
        category,
        difficulty,
        options,
        correctAnswer,
        correctOptionIndex,
        explanation,
        explanationUrl,
        imageUrl,
        points,
        timeLimit,
        tags,
        sourceReference,
        createdAt,
        updatedAt,
        timesAsked,
        timesCorrect,
        timesWrong,
      ];
}

@JsonSerializable()
class QuestionAnswerModel extends Equatable {
  @JsonKey(name: 'answer_id')
  final String answerId;
  
  @JsonKey(name: 'question_id')
  final String questionId;
  
  @JsonKey(name: 'player_id')
  final String playerId;
  
  @JsonKey(name: 'game_id')
  final String gameId;
  
  @JsonKey(name: 'selected_answer')
  final String selectedAnswer;
  
  @JsonKey(name: 'selected_option_index')
  final int? selectedOptionIndex;
  
  @JsonKey(name: 'is_correct')
  final bool isCorrect;
  
  @JsonKey(name: 'time_taken')
  final int timeTaken; // in seconds
  
  @JsonKey(name: 'points_earned')
  final int pointsEarned;
  
  @JsonKey(name: 'answered_at')
  final DateTime answeredAt;

  const QuestionAnswerModel({
    required this.answerId,
    required this.questionId,
    required this.playerId,
    required this.gameId,
    required this.selectedAnswer,
    this.selectedOptionIndex,
    required this.isCorrect,
    required this.timeTaken,
    required this.pointsEarned,
    required this.answeredAt,
  });

  factory QuestionAnswerModel.fromJson(Map<String, dynamic> json) =>
      _$QuestionAnswerModelFromJson(json);

  Map<String, dynamic> toJson() => _$QuestionAnswerModelToJson(this);

  @override
  List<Object?> get props => [
        answerId,
        questionId,
        playerId,
        gameId,
        selectedAnswer,
        selectedOptionIndex,
        isCorrect,
        timeTaken,
        pointsEarned,
        answeredAt,
      ];
}