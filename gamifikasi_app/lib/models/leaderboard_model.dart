import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardModel {
  final String id;
  final String entityId;
  final String entityType;
  final String entityName;
  final int rank;
  final int totalPoints;
  final int challengesCompleted;
  final double averageAccuracy;
  final DateTime lastUpdated;
  final String photoUrl;
  final String leaderboardType;

  LeaderboardModel({
    required this.id,
    required this.entityId,
    required this.entityType,
    required this.entityName,
    required this.rank,
    required this.totalPoints,
    required this.challengesCompleted,
    required this.averageAccuracy,
    required this.lastUpdated,
    required this.photoUrl,
    this.leaderboardType = 'overall',
  });

  factory LeaderboardModel.fromJson(Map<String, dynamic> json) {
    return LeaderboardModel(
      id: json['id'] ?? '',
      entityId: json['entityId'] ?? '',
      entityType: json['entityType'] ?? 'user',
      entityName: json['entityName'] ?? '',
      rank: json['rank'] ?? 0,
      totalPoints: json['totalPoints'] ?? 0,
      challengesCompleted: json['challengesCompleted'] ?? 0,
      averageAccuracy: (json['averageAccuracy'] ?? 0.0).toDouble(),
      lastUpdated: json['lastUpdated'] != null
          ? (json['lastUpdated'] as Timestamp).toDate()
          : DateTime.now(),
      photoUrl: json['photoUrl'] ?? '',
      leaderboardType: json['leaderboardType'] ?? 'overall',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'entityId': entityId,
      'entityType': entityType,
      'entityName': entityName,
      'rank': rank,
      'totalPoints': totalPoints,
      'challengesCompleted': challengesCompleted,
      'averageAccuracy': averageAccuracy,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'photoUrl': photoUrl,
      'leaderboardType': leaderboardType,
    };
  }

  LeaderboardModel copyWith({
    String? id,
    String? entityId,
    String? entityType,
    String? entityName,
    int? rank,
    int? totalPoints,
    int? challengesCompleted,
    double? averageAccuracy,
    DateTime? lastUpdated,
    String? photoUrl,
    String? leaderboardType,
  }) {
    return LeaderboardModel(
      id: id ?? this.id,
      entityId: entityId ?? this.entityId,
      entityType: entityType ?? this.entityType,
      entityName: entityName ?? this.entityName,
      rank: rank ?? this.rank,
      totalPoints: totalPoints ?? this.totalPoints,
      challengesCompleted: challengesCompleted ?? this.challengesCompleted,
      averageAccuracy: averageAccuracy ?? this.averageAccuracy,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      photoUrl: photoUrl ?? this.photoUrl,
      leaderboardType: leaderboardType ?? this.leaderboardType,
    );
  }
}
