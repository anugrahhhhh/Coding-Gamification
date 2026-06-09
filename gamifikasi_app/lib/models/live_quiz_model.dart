import 'package:cloud_firestore/cloud_firestore.dart';

class LiveQuizModel {
  final String id;
  final String title;
  final String description;
  final String createdBy;
  final DateTime createdAt;
  final DateTime startTime;
  final DateTime endTime;
  final int durationMinutes;
  final List<LiveQuizQuestion> questions;
  final bool isActive;
  final bool isPublished;
  final String quizType;
  final int totalPoints;
  final bool allowGroupParticipation;
  final bool allowIndividualParticipation;
  final List<String> classIds;

  LiveQuizModel({
    required this.id,
    required this.title,
    required this.description,
    required this.createdBy,
    required this.createdAt,
    required this.startTime,
    required this.endTime,
    required this.durationMinutes,
    required this.questions,
    required this.isActive,
    required this.isPublished,
    required this.quizType,
    required this.totalPoints,
    required this.allowGroupParticipation,
    required this.allowIndividualParticipation,
    required this.classIds,
  });

  factory LiveQuizModel.fromJson(Map<String, dynamic> json) {
    return LiveQuizModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      createdBy: json['createdBy'] ?? '',
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      startTime: json['startTime'] != null
          ? (json['startTime'] as Timestamp).toDate()
          : DateTime.now(),
      endTime: json['endTime'] != null
          ? (json['endTime'] as Timestamp).toDate()
          : DateTime.now().add(const Duration(hours: 1)),
      durationMinutes: json['durationMinutes'] ?? 30,
      questions: json['questions'] != null
          ? List<LiveQuizQuestion>.from(
              (json['questions'] as List).map((q) => LiveQuizQuestion.fromJson(q)))
          : [],
      isActive: json['isActive'] ?? false,
      isPublished: json['isPublished'] ?? false,
      quizType: json['quizType'] ?? 'multiple_choice',
      totalPoints: json['totalPoints'] ?? 100,
      allowGroupParticipation: json['allowGroupParticipation'] ?? true,
      allowIndividualParticipation: json['allowIndividualParticipation'] ?? true,
      classIds: List<String>.from(json['classIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'durationMinutes': durationMinutes,
      'questions': questions.map((q) => q.toJson()).toList(),
      'isActive': isActive,
      'isPublished': isPublished,
      'quizType': quizType,
      'totalPoints': totalPoints,
      'allowGroupParticipation': allowGroupParticipation,
      'allowIndividualParticipation': allowIndividualParticipation,
      'classIds': classIds,
    };
  }

  LiveQuizModel copyWith({
    String? id,
    String? title,
    String? description,
    String? createdBy,
    DateTime? createdAt,
    DateTime? startTime,
    DateTime? endTime,
    int? durationMinutes,
    List<LiveQuizQuestion>? questions,
    bool? isActive,
    bool? isPublished,
    String? quizType,
    int? totalPoints,
    bool? allowGroupParticipation,
    bool? allowIndividualParticipation,
    List<String>? classIds,
  }) {
    return LiveQuizModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      questions: questions ?? this.questions,
      isActive: isActive ?? this.isActive,
      isPublished: isPublished ?? this.isPublished,
      quizType: quizType ?? this.quizType,
      totalPoints: totalPoints ?? this.totalPoints,
      allowGroupParticipation: allowGroupParticipation ?? this.allowGroupParticipation,
      allowIndividualParticipation: allowIndividualParticipation ?? this.allowIndividualParticipation,
      classIds: classIds ?? this.classIds,
    );
  }
}

class LiveQuizQuestion {
  final String id;
  final String question;
  final String questionType;
  final List<String> options;
  final String correctAnswer;
  final int points;
  final String? explanation;

  LiveQuizQuestion({
    required this.id,
    required this.question,
    required this.questionType,
    required this.options,
    required this.correctAnswer,
    required this.points,
    this.explanation,
  });

  factory LiveQuizQuestion.fromJson(Map<String, dynamic> json) {
    return LiveQuizQuestion(
      id: json['id'] ?? '',
      question: json['question'] ?? '',
      questionType: json['questionType'] ?? 'multiple_choice',
      options: List<String>.from(json['options'] ?? []),
      correctAnswer: json['correctAnswer'] ?? '',
      points: json['points'] ?? 10,
      explanation: json['explanation'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'questionType': questionType,
      'options': options,
      'correctAnswer': correctAnswer,
      'points': points,
      'explanation': explanation,
    };
  }
}

class LiveQuizResponse {
  final String id;
  final String quizId;
  final String respondentId;
  final String respondentName;
  final String respondentType;
  final String? groupId;
  final List<QuestionResponse> responses;
  final int totalScore;
  final double accuracy;
  final DateTime startTime;
  final DateTime endTime;
  final int timeSpentSeconds;
  final bool isCompleted;

  LiveQuizResponse({
    required this.id,
    required this.quizId,
    required this.respondentId,
    required this.respondentName,
    required this.respondentType,
    this.groupId,
    required this.responses,
    required this.totalScore,
    required this.accuracy,
    required this.startTime,
    required this.endTime,
    required this.timeSpentSeconds,
    required this.isCompleted,
  });

  factory LiveQuizResponse.fromJson(Map<String, dynamic> json) {
    return LiveQuizResponse(
      id: json['id'] ?? '',
      quizId: json['quizId'] ?? '',
      respondentId: json['respondentId'] ?? '',
      respondentName: json['respondentName'] ?? '',
      respondentType: json['respondentType'] ?? 'individual',
      groupId: json['groupId'],
      responses: json['responses'] != null
          ? List<QuestionResponse>.from(
              (json['responses'] as List).map((r) => QuestionResponse.fromJson(r)))
          : [],
      totalScore: json['totalScore'] ?? 0,
      accuracy: (json['accuracy'] ?? 0.0).toDouble(),
      startTime: json['startTime'] != null
          ? (json['startTime'] as Timestamp).toDate()
          : DateTime.now(),
      endTime: json['endTime'] != null
          ? (json['endTime'] as Timestamp).toDate()
          : DateTime.now(),
      timeSpentSeconds: json['timeSpentSeconds'] ?? 0,
      isCompleted: json['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quizId': quizId,
      'respondentId': respondentId,
      'respondentName': respondentName,
      'respondentType': respondentType,
      'groupId': groupId,
      'responses': responses.map((r) => r.toJson()).toList(),
      'totalScore': totalScore,
      'accuracy': accuracy,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'timeSpentSeconds': timeSpentSeconds,
      'isCompleted': isCompleted,
    };
  }
}

class QuestionResponse {
  final String questionId;
  final String selectedAnswer;
  final bool isCorrect;
  final int scoreObtained;
  final int timeSpentSeconds;

  QuestionResponse({
    required this.questionId,
    required this.selectedAnswer,
    required this.isCorrect,
    required this.scoreObtained,
    required this.timeSpentSeconds,
  });

  factory QuestionResponse.fromJson(Map<String, dynamic> json) {
    return QuestionResponse(
      questionId: json['questionId'] ?? '',
      selectedAnswer: json['selectedAnswer'] ?? '',
      isCorrect: json['isCorrect'] ?? false,
      scoreObtained: json['scoreObtained'] ?? 0,
      timeSpentSeconds: json['timeSpentSeconds'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'selectedAnswer': selectedAnswer,
      'isCorrect': isCorrect,
      'scoreObtained': scoreObtained,
      'timeSpentSeconds': timeSpentSeconds,
    };
  }
}
