import 'package:cloud_firestore/cloud_firestore.dart';

class ScoreModel {
  final String id;
  final String userId;
  final String groupId;
  final String challengeId;
  final int pointsEarned;
  final double accuracy;
  final DateTime earnedAt;
  final String submissionId;

  ScoreModel({
    required this.id,
    required this.userId,
    required this.groupId,
    required this.challengeId,
    required this.pointsEarned,
    required this.accuracy,
    required this.earnedAt,
    required this.submissionId,
  });

  factory ScoreModel.fromJson(Map<String, dynamic> json) {
    return ScoreModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      groupId: json['groupId'] ?? '',
      challengeId: json['challengeId'] ?? '',
      pointsEarned: json['pointsEarned'] ?? 0,
      accuracy: (json['accuracy'] ?? 0.0).toDouble(),
      earnedAt: json['earnedAt'] != null
          ? (json['earnedAt'] as Timestamp).toDate()
          : DateTime.now(),
      submissionId: json['submissionId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'groupId': groupId,
      'challengeId': challengeId,
      'pointsEarned': pointsEarned,
      'accuracy': accuracy,
      'earnedAt': Timestamp.fromDate(earnedAt),
      'submissionId': submissionId,
    };
  }
}
