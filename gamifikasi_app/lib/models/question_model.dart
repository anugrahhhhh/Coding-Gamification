import 'package:cloud_firestore/cloud_firestore.dart';

class QuestionModel {
  final String id;
  final String title;
  final String description;
  final String questionText;
  final String correctAnswer;
  final List<String> options;
  final String questionType;
  final String difficulty;
  final int pointsValue;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String subject;
  final bool isActive;

  QuestionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.questionText,
    required this.correctAnswer,
    required this.options,
    required this.questionType,
    required this.difficulty,
    required this.pointsValue,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.subject,
    required this.isActive,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      questionText: json['questionText'] ?? '',
      correctAnswer: json['correctAnswer'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      questionType: json['questionType'] ?? 'multiple_choice',
      difficulty: json['difficulty'] ?? 'easy',
      pointsValue: json['pointsValue'] ?? 10,
      createdBy: json['createdBy'] ?? '',
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? (json['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
      subject: json['subject'] ?? 'physics',
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'questionText': questionText,
      'correctAnswer': correctAnswer,
      'options': options,
      'questionType': questionType,
      'difficulty': difficulty,
      'pointsValue': pointsValue,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'subject': subject,
      'isActive': isActive,
    };
  }

  QuestionModel copyWith({
    String? id,
    String? title,
    String? description,
    String? questionText,
    String? correctAnswer,
    List<String>? options,
    String? questionType,
    String? difficulty,
    int? pointsValue,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? subject,
    bool? isActive,
  }) {
    return QuestionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      questionText: questionText ?? this.questionText,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      options: options ?? this.options,
      questionType: questionType ?? this.questionType,
      difficulty: difficulty ?? this.difficulty,
      pointsValue: pointsValue ?? this.pointsValue,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      subject: subject ?? this.subject,
      isActive: isActive ?? this.isActive,
    );
  }
}
