import 'package:cloud_firestore/cloud_firestore.dart';

class SubmissionModel {
  final String id;
  final String userId;
  final String challengeId;
  final String answer;
  final double aiScore;
  final int pointsEarned;
  final String status;
  final DateTime submittedAt;
  final String feedback;
  final String groupId;
  final bool isGroupSubmission;

  SubmissionModel({
    required this.id,
    required this.userId,
    required this.challengeId,
    required this.answer,
    required this.aiScore,
    required this.pointsEarned,
    required this.status,
    required this.submittedAt,
    required this.feedback,
    required this.groupId,
    required this.isGroupSubmission,
  });

  factory SubmissionModel.fromJson(Map<String, dynamic> json) {
    return SubmissionModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      challengeId: json['challengeId'] ?? '',
      answer: json['answer'] ?? '',
      aiScore: (json['aiScore'] ?? 0.0).toDouble(),
      pointsEarned: json['pointsEarned'] ?? 0,
      status: json['status'] ?? 'pending',
      submittedAt: json['submittedAt'] != null
          ? (json['submittedAt'] as Timestamp).toDate()
          : DateTime.now(),
      feedback: json['feedback'] ?? '',
      groupId: json['groupId'] ?? '',
      isGroupSubmission: json['isGroupSubmission'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'challengeId': challengeId,
      'answer': answer,
      'aiScore': aiScore,
      'pointsEarned': pointsEarned,
      'status': status,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'feedback': feedback,
      'groupId': groupId,
      'isGroupSubmission': isGroupSubmission,
    };
  }

  SubmissionModel copyWith({
    String? id,
    String? userId,
    String? challengeId,
    String? answer,
    double? aiScore,
    int? pointsEarned,
    String? status,
    DateTime? submittedAt,
    String? feedback,
    String? groupId,
    bool? isGroupSubmission,
  }) {
    return SubmissionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      challengeId: challengeId ?? this.challengeId,
      answer: answer ?? this.answer,
      aiScore: aiScore ?? this.aiScore,
      pointsEarned: pointsEarned ?? this.pointsEarned,
      status: status ?? this.status,
      submittedAt: submittedAt ?? this.submittedAt,
      feedback: feedback ?? this.feedback,
      groupId: groupId ?? this.groupId,
      isGroupSubmission: isGroupSubmission ?? this.isGroupSubmission,
    );
  }
}
