import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String fullName;
  final String role;
  final String photoUrl;
  final int totalPoints;
  final int rank;
  final DateTime createdAt;
  final DateTime lastLogin;
  final bool isActive;
  final List<String> groupIds;
  final List<String> competitionIds;

  UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.role,
    required this.photoUrl,
    required this.totalPoints,
    required this.rank,
    required this.createdAt,
    required this.lastLogin,
    required this.isActive,
    required this.groupIds,
    required this.competitionIds,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      email: json['email'] ?? '',
      fullName: json['fullName'] ?? '',
      role: json['role'] ?? 'student',
      photoUrl: json['photoUrl'] ?? '',
      totalPoints: json['totalPoints'] ?? 0,
      rank: json['rank'] ?? 0,
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      lastLogin: json['lastLogin'] != null
          ? (json['lastLogin'] as Timestamp).toDate()
          : DateTime.now(),
      isActive: json['isActive'] ?? true,
      groupIds: List<String>.from(json['groupIds'] ?? []),
      competitionIds: List<String>.from(json['competitionIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'role': role,
      'photoUrl': photoUrl,
      'totalPoints': totalPoints,
      'rank': rank,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLogin': Timestamp.fromDate(lastLogin),
      'isActive': isActive,
      'groupIds': groupIds,
      'competitionIds': competitionIds,
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? fullName,
    String? role,
    String? photoUrl,
    int? totalPoints,
    int? rank,
    DateTime? createdAt,
    DateTime? lastLogin,
    bool? isActive,
    List<String>? groupIds,
    List<String>? competitionIds,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      totalPoints: totalPoints ?? this.totalPoints,
      rank: rank ?? this.rank,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      isActive: isActive ?? this.isActive,
      groupIds: groupIds ?? this.groupIds,
      competitionIds: competitionIds ?? this.competitionIds,
    );
  }
}
