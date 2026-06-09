import 'package:cloud_firestore/cloud_firestore.dart';

class CompetitionModel {
  final String id;
  final String title;
  final String description;
  final int quota;
  final int registeredCount;
  final int individualQuota;
  final int groupQuota;
  final int individualRegisteredCount;
  final int groupRegisteredCount;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final String createdBy;
  final DateTime createdAt;
  final List<String> registeredUsers;
  final List<String> registeredGroups;
  final String competitionType;
  final int maxTeamSize;
  final List<String> questionIds;

  CompetitionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.quota,
    required this.registeredCount,
    required this.individualQuota,
    required this.groupQuota,
    required this.individualRegisteredCount,
    required this.groupRegisteredCount,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.createdBy,
    required this.createdAt,
    required this.registeredUsers,
    required this.registeredGroups,
    required this.competitionType,
    required this.maxTeamSize,
    this.questionIds = const [],
  });

  factory CompetitionModel.fromJson(Map<String, dynamic> json) {
    return CompetitionModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      quota: json['quota'] ?? 0,
      registeredCount: json['registeredCount'] ?? 0,
      individualQuota: json['individualQuota'] ?? 0,
      groupQuota: json['groupQuota'] ?? 0,
      individualRegisteredCount: json['individualRegisteredCount'] ?? 0,
      groupRegisteredCount: json['groupRegisteredCount'] ?? 0,
      startDate: json['startDate'] != null
          ? (json['startDate'] as Timestamp).toDate()
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? (json['endDate'] as Timestamp).toDate()
          : DateTime.now(),
      status: json['status'] ?? 'upcoming',
      createdBy: json['createdBy'] ?? '',
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      registeredUsers: List<String>.from(json['registeredUsers'] ?? []),
      registeredGroups: List<String>.from(json['registeredGroups'] ?? []),
      competitionType: json['competitionType'] ?? 'individual',
      maxTeamSize: json['maxTeamSize'] ?? 1,
      questionIds: List<String>.from(json['questionIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'quota': quota,
      'registeredCount': registeredCount,
      'individualQuota': individualQuota,
      'groupQuota': groupQuota,
      'individualRegisteredCount': individualRegisteredCount,
      'groupRegisteredCount': groupRegisteredCount,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'status': status,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'registeredUsers': registeredUsers,
      'registeredGroups': registeredGroups,
      'competitionType': competitionType,
      'maxTeamSize': maxTeamSize,
      'questionIds': questionIds,
    };
  }

  CompetitionModel copyWith({
    String? id,
    String? title,
    String? description,
    int? quota,
    int? registeredCount,
    int? individualQuota,
    int? groupQuota,
    int? individualRegisteredCount,
    int? groupRegisteredCount,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    String? createdBy,
    DateTime? createdAt,
    List<String>? registeredUsers,
    List<String>? registeredGroups,
    String? competitionType,
    int? maxTeamSize,
    List<String>? questionIds,
  }) {
    return CompetitionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      quota: quota ?? this.quota,
      registeredCount: registeredCount ?? this.registeredCount,
      individualQuota: individualQuota ?? this.individualQuota,
      groupQuota: groupQuota ?? this.groupQuota,
      individualRegisteredCount: individualRegisteredCount ?? this.individualRegisteredCount,
      groupRegisteredCount: groupRegisteredCount ?? this.groupRegisteredCount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      registeredUsers: registeredUsers ?? this.registeredUsers,
      registeredGroups: registeredGroups ?? this.registeredGroups,
      competitionType: competitionType ?? this.competitionType,
      maxTeamSize: maxTeamSize ?? this.maxTeamSize,
      questionIds: questionIds ?? this.questionIds,
    );
  }
}

class CompetitionResponse {
  final String id;
  final String competitionId;
  final String respondentId;
  final String respondentName;
  final String respondentType;
  final String? groupId;
  final List<CompetitionQuestionResponse> responses;
  final int totalScore;
  final double accuracy;
  final DateTime submittedAt;
  final bool isCompleted;

  CompetitionResponse({
    required this.id,
    required this.competitionId,
    required this.respondentId,
    required this.respondentName,
    required this.respondentType,
    this.groupId,
    required this.responses,
    required this.totalScore,
    required this.accuracy,
    required this.submittedAt,
    required this.isCompleted,
  });

  factory CompetitionResponse.fromJson(Map<String, dynamic> json) {
    return CompetitionResponse(
      id: json['id'] ?? '',
      competitionId: json['competitionId'] ?? '',
      respondentId: json['respondentId'] ?? '',
      respondentName: json['respondentName'] ?? '',
      respondentType: json['respondentType'] ?? 'individual',
      groupId: json['groupId'],
      responses: json['responses'] != null
          ? List<CompetitionQuestionResponse>.from(
              (json['responses'] as List).map((r) => CompetitionQuestionResponse.fromJson(r)))
          : [],
      totalScore: json['totalScore'] ?? 0,
      accuracy: (json['accuracy'] ?? 0.0).toDouble(),
      submittedAt: json['submittedAt'] != null
          ? (json['submittedAt'] as Timestamp).toDate()
          : DateTime.now(),
      isCompleted: json['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'competitionId': competitionId,
      'respondentId': respondentId,
      'respondentName': respondentName,
      'respondentType': respondentType,
      'groupId': groupId,
      'responses': responses.map((r) => r.toJson()).toList(),
      'totalScore': totalScore,
      'accuracy': accuracy,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'isCompleted': isCompleted,
    };
  }

  CompetitionResponse copyWith({
    String? id,
    String? competitionId,
    String? respondentId,
    String? respondentName,
    String? respondentType,
    String? groupId,
    List<CompetitionQuestionResponse>? responses,
    int? totalScore,
    double? accuracy,
    DateTime? submittedAt,
    bool? isCompleted,
  }) {
    return CompetitionResponse(
      id: id ?? this.id,
      competitionId: competitionId ?? this.competitionId,
      respondentId: respondentId ?? this.respondentId,
      respondentName: respondentName ?? this.respondentName,
      respondentType: respondentType ?? this.respondentType,
      groupId: groupId ?? this.groupId,
      responses: responses ?? this.responses,
      totalScore: totalScore ?? this.totalScore,
      accuracy: accuracy ?? this.accuracy,
      submittedAt: submittedAt ?? this.submittedAt,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class CompetitionQuestionResponse {
  final String questionId;
  final String selectedAnswer;
  final bool isCorrect;
  final int scoreObtained;
  final double aiScore;

  CompetitionQuestionResponse({
    required this.questionId,
    required this.selectedAnswer,
    required this.isCorrect,
    required this.scoreObtained,
    required this.aiScore,
  });

  factory CompetitionQuestionResponse.fromJson(Map<String, dynamic> json) {
    return CompetitionQuestionResponse(
      questionId: json['questionId'] ?? '',
      selectedAnswer: json['selectedAnswer'] ?? '',
      isCorrect: json['isCorrect'] ?? false,
      scoreObtained: json['scoreObtained'] ?? 0,
      aiScore: (json['aiScore'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'selectedAnswer': selectedAnswer,
      'isCorrect': isCorrect,
      'scoreObtained': scoreObtained,
      'aiScore': aiScore,
    };
  }
}
