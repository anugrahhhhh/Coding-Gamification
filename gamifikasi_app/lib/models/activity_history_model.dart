import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityHistoryModel {
  final String id;
  final String userId;
  final String activityType;
  final String activityName;
  final String category;
  final double aiScore;
  final int pointsEarned;
  final DateTime submittedAt;
  final String feedback;
  final Map<String, dynamic> metadata;

  ActivityHistoryModel({
    required this.id,
    required this.userId,
    required this.activityType,
    required this.activityName,
    required this.category,
    required this.aiScore,
    required this.pointsEarned,
    required this.submittedAt,
    required this.feedback,
    this.metadata = const {},
  });

  factory ActivityHistoryModel.fromJson(Map<String, dynamic> json) {
    return ActivityHistoryModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      activityType: json['activityType'] ?? '',
      activityName: json['activityName'] ?? '',
      category: json['category'] ?? '',
      aiScore: (json['aiScore'] ?? 0.0).toDouble(),
      pointsEarned: json['pointsEarned'] ?? 0,
      submittedAt: json['submittedAt'] != null
          ? (json['submittedAt'] as Timestamp).toDate()
          : DateTime.now(),
      feedback: json['feedback'] ?? '',
      metadata: json['metadata'] ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'activityType': activityType,
      'activityName': activityName,
      'category': category,
      'aiScore': aiScore,
      'pointsEarned': pointsEarned,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'feedback': feedback,
      'metadata': metadata,
    };
  }

  int getAccuracyPercentage() {
    return (aiScore * 100).round();
  }

  String getScoreLevel() {
    if (aiScore >= 0.95) return 'Sempurna';
    if (aiScore >= 0.80) return 'Baik';
    if (aiScore >= 0.70) return 'Cukup Baik';
    if (aiScore >= 0.50) return 'Cukup';
    if (aiScore >= 0.10) return 'Kurang';
    return 'Kurang Memuaskan';
  }

  bool isFullScore() {
    return pointsEarned > 0 && (aiScore > 0.80);
  }

  bool isPartialScore() {
    return pointsEarned > 0 && (aiScore >= 0.10 && aiScore <= 0.80);
  }

  bool isNoScore() {
    return pointsEarned == 0;
  }
}

class UserActivityStats {
  final String userId;
  final int totalPointsEarned;
  final int totalActivitiesCompleted;
  final double averageAccuracy;
  final Map<String, int> pointsByCategory;
  final Map<String, int> activitiesByCategory;
  final DateTime lastActivityAt;

  UserActivityStats({
    required this.userId,
    required this.totalPointsEarned,
    required this.totalActivitiesCompleted,
    required this.averageAccuracy,
    required this.pointsByCategory,
    required this.activitiesByCategory,
    required this.lastActivityAt,
  });

  factory UserActivityStats.fromActivityList(
    String userId,
    List<ActivityHistoryModel> activities,
  ) {
    if (activities.isEmpty) {
      return UserActivityStats(
        userId: userId,
        totalPointsEarned: 0,
        totalActivitiesCompleted: 0,
        averageAccuracy: 0.0,
        pointsByCategory: {},
        activitiesByCategory: {},
        lastActivityAt: DateTime.now(),
      );
    }

    int totalPoints = 0;
    double totalAccuracy = 0.0;
    Map<String, int> pointsByCategory = {};
    Map<String, int> activitiesByCategory = {};

    for (final activity in activities) {
      totalPoints += activity.pointsEarned;
      totalAccuracy += activity.aiScore;

      pointsByCategory[activity.category] =
          (pointsByCategory[activity.category] ?? 0) + activity.pointsEarned;

      activitiesByCategory[activity.category] =
          (activitiesByCategory[activity.category] ?? 0) + 1;
    }

    return UserActivityStats(
      userId: userId,
      totalPointsEarned: totalPoints,
      totalActivitiesCompleted: activities.length,
      averageAccuracy: totalAccuracy / activities.length,
      pointsByCategory: pointsByCategory,
      activitiesByCategory: activitiesByCategory,
      lastActivityAt: activities.first.submittedAt,
    );
  }

  int getAverageAccuracyPercentage() {
    return (averageAccuracy * 100).round();
  }
}
