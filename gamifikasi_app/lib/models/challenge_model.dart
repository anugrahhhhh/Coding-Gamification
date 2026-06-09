import 'package:cloud_firestore/cloud_firestore.dart';

class ChallengeModel {
  final String id;
  final String title;
  final String description;
  final String content;
  final String expectedAnswer;
  final String difficulty;
  final int pointsValue;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int totalSubmissions;
  final int successfulSubmissions;
  final List<String> tags;
  final String language;
  final bool isActive;

  ChallengeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.expectedAnswer,
    required this.difficulty,
    required this.pointsValue,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.totalSubmissions,
    required this.successfulSubmissions,
    required this.tags,
    required this.language,
    required this.isActive,
  });

  factory ChallengeModel.fromJson(Map<String, dynamic> json) {
    return ChallengeModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      content: json['content'] ?? '',
      expectedAnswer: json['expectedAnswer'] ?? '',
      difficulty: json['difficulty'] ?? 'easy',
      pointsValue: json['pointsValue'] ?? 10,
      createdBy: json['createdBy'] ?? '',
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? (json['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
      totalSubmissions: json['totalSubmissions'] ?? 0,
      successfulSubmissions: json['successfulSubmissions'] ?? 0,
      tags: List<String>.from(json['tags'] ?? []),
      language: json['language'] ?? 'dart',
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'content': content,
      'expectedAnswer': expectedAnswer,
      'difficulty': difficulty,
      'pointsValue': pointsValue,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'totalSubmissions': totalSubmissions,
      'successfulSubmissions': successfulSubmissions,
      'tags': tags,
      'language': language,
      'isActive': isActive,
    };
  }

  ChallengeModel copyWith({
    String? id,
    String? title,
    String? description,
    String? content,
    String? expectedAnswer,
    String? difficulty,
    int? pointsValue,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? totalSubmissions,
    int? successfulSubmissions,
    List<String>? tags,
    String? language,
    bool? isActive,
  }) {
    return ChallengeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      content: content ?? this.content,
      expectedAnswer: expectedAnswer ?? this.expectedAnswer,
      difficulty: difficulty ?? this.difficulty,
      pointsValue: pointsValue ?? this.pointsValue,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      totalSubmissions: totalSubmissions ?? this.totalSubmissions,
      successfulSubmissions: successfulSubmissions ?? this.successfulSubmissions,
      tags: tags ?? this.tags,
      language: language ?? this.language,
      isActive: isActive ?? this.isActive,
    );
  }
}
