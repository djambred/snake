// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tb_question_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TBQuestionModel _$TBQuestionModelFromJson(Map<String, dynamic> json) =>
    TBQuestionModel(
      questionId: json['question_id'] as String,
      questionText: json['question_text'] as String,
      questionType: json['question_type'] as String,
      category: json['category'] as String,
      difficulty: json['difficulty'] as String,
      options:
          (json['options'] as List<dynamic>).map((e) => e as String).toList(),
      correctAnswer: json['correct_answer'] as String,
      correctOptionIndex: (json['correct_option_index'] as num?)?.toInt(),
      explanation: json['explanation'] as String?,
      explanationUrl: json['explanation_url'] as String?,
      imageUrl: json['image_url'] as String?,
      points: (json['points'] as num?)?.toInt() ?? 10,
      timeLimit: (json['time_limit'] as num?)?.toInt() ?? 30,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
      sourceReference: json['source_reference'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      timesAsked: (json['times_asked'] as num?)?.toInt() ?? 0,
      timesCorrect: (json['times_correct'] as num?)?.toInt() ?? 0,
      timesWrong: (json['times_wrong'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$TBQuestionModelToJson(TBQuestionModel instance) =>
    <String, dynamic>{
      'question_id': instance.questionId,
      'question_text': instance.questionText,
      'question_type': instance.questionType,
      'category': instance.category,
      'difficulty': instance.difficulty,
      'options': instance.options,
      'correct_answer': instance.correctAnswer,
      'correct_option_index': instance.correctOptionIndex,
      'explanation': instance.explanation,
      'explanation_url': instance.explanationUrl,
      'image_url': instance.imageUrl,
      'points': instance.points,
      'time_limit': instance.timeLimit,
      'tags': instance.tags,
      'source_reference': instance.sourceReference,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'times_asked': instance.timesAsked,
      'times_correct': instance.timesCorrect,
      'times_wrong': instance.timesWrong,
    };

QuestionAnswerModel _$QuestionAnswerModelFromJson(Map<String, dynamic> json) =>
    QuestionAnswerModel(
      answerId: json['answer_id'] as String,
      questionId: json['question_id'] as String,
      playerId: json['player_id'] as String,
      gameId: json['game_id'] as String,
      selectedAnswer: json['selected_answer'] as String,
      selectedOptionIndex: (json['selected_option_index'] as num?)?.toInt(),
      isCorrect: json['is_correct'] as bool,
      timeTaken: (json['time_taken'] as num).toInt(),
      pointsEarned: (json['points_earned'] as num).toInt(),
      answeredAt: DateTime.parse(json['answered_at'] as String),
    );

Map<String, dynamic> _$QuestionAnswerModelToJson(
        QuestionAnswerModel instance) =>
    <String, dynamic>{
      'answer_id': instance.answerId,
      'question_id': instance.questionId,
      'player_id': instance.playerId,
      'game_id': instance.gameId,
      'selected_answer': instance.selectedAnswer,
      'selected_option_index': instance.selectedOptionIndex,
      'is_correct': instance.isCorrect,
      'time_taken': instance.timeTaken,
      'points_earned': instance.pointsEarned,
      'answered_at': instance.answeredAt.toIso8601String(),
    };
