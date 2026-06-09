import 'package:uuid/uuid.dart';
import 'package:logger/logger.dart';
import '../models/submission_model.dart';
import '../config/constants.dart';
import 'firebase_service.dart';
import 'ai_analysis_service.dart';
import 'auth_service.dart';
import 'activity_history_service.dart';
import 'leaderboard_updater_service.dart';

class SubmissionService {
  final FirebaseService _firebaseService = FirebaseService();
  final AIAnalysisService _aiAnalysisService = AIAnalysisService();
  final AuthService _authService = AuthService();
  final ActivityHistoryService _activityHistoryService = ActivityHistoryService();
  final LeaderboardUpdaterService _leaderboardUpdaterService = LeaderboardUpdaterService();
  final Logger _logger = Logger();

  Future<bool> submitAnswer({
    required String userId,
    required String challengeId,
    required String answer,
    required String expectedAnswer,
    required int maxPoints,
    String? groupId,
    bool isGroupSubmission = false,
  }) async {
    try {
      final aiScore = await _aiAnalysisService.analyzeAnswer(
        userAnswer: answer,
        expectedAnswer: expectedAnswer,
      );

      final pointsEarned = _aiAnalysisService.calculatePoints(
        aiScore: aiScore,
        maxPoints: maxPoints,
      );

      final feedback = _aiAnalysisService.generateFeedback(aiScore);

      final submission = SubmissionModel(
        id: const Uuid().v4(),
        userId: userId,
        challengeId: challengeId,
        answer: answer,
        aiScore: aiScore,
        pointsEarned: pointsEarned,
        status: 'completed',
        submittedAt: DateTime.now(),
        feedback: feedback,
        groupId: groupId ?? '',
        isGroupSubmission: isGroupSubmission,
      );

      await _firebaseService.setDocument(
        FirebaseCollections.submissions,
        submission.id,
        submission.toJson(),
      );

      await _authService.updateUserPoints(
        userId: userId,
        points: pointsEarned,
      );

      final userData = await _firebaseService.getDocument(
        FirebaseCollections.users,
        userId,
      );
      final userName = userData?['fullName'] ?? userData?['name'] ?? 'User';
      final photoUrl = userData?['photoUrl'] ?? '';

      await _leaderboardUpdaterService.updateLeaderboardOnSubmission(
        userId: userId,
        userName: userName,
        photoUrl: photoUrl,
        pointsEarned: pointsEarned,
        aiScore: aiScore,
        submissionType: 'challenge',
        groupId: groupId,
      );

      await _activityHistoryService.recordActivity(
        userId: userId,
        activityType: 'challenge_submission',
        activityName: 'Pengumpulan Tantangan',
        category: 'Tantangan',
        aiScore: aiScore,
        pointsEarned: pointsEarned,
        feedback: feedback,
        metadata: {
          'challengeId': challengeId,
          'submissionId': submission.id,
          'groupId': groupId,
          'isGroupSubmission': isGroupSubmission,
        },
      );

      _logger.i('Submission created: ${submission.id}');
      return true;
    } catch (e) {
      _logger.e('Error submitting answer: $e');
      return false;
    }
  }

  Future<SubmissionModel?> getSubmission(String submissionId) async {
    try {
      final data = await _firebaseService.getDocument(
        FirebaseCollections.submissions,
        submissionId,
      );

      if (data != null) {
        return SubmissionModel.fromJson(data);
      }
      return null;
    } catch (e) {
      _logger.e('Error getting submission: $e');
      return null;
    }
  }

  Future<List<SubmissionModel>> getUserSubmissions(String userId) async {
    try {
      final docs = await _firebaseService.queryDocuments(
        FirebaseCollections.submissions,
        'userId',
        userId,
      );

      return docs.map((doc) => SubmissionModel.fromJson(doc)).toList();
    } catch (e) {
      _logger.e('Error getting user submissions: $e');
      return [];
    }
  }

  Future<List<SubmissionModel>> getChallengeSubmissions(
      String challengeId) async {
    try {
      final docs = await _firebaseService.queryDocuments(
        FirebaseCollections.submissions,
        'challengeId',
        challengeId,
      );

      return docs.map((doc) => SubmissionModel.fromJson(doc)).toList();
    } catch (e) {
      _logger.e('Error getting challenge submissions: $e');
      return [];
    }
  }

  Future<List<SubmissionModel>> getGroupSubmissions(String groupId) async {
    try {
      final docs = await _firebaseService.queryDocuments(
        FirebaseCollections.submissions,
        'groupId',
        groupId,
      );

      return docs.map((doc) => SubmissionModel.fromJson(doc)).toList();
    } catch (e) {
      _logger.e('Error getting group submissions: $e');
      return [];
    }
  }

  Future<bool> updateSubmission(SubmissionModel submission) async {
    try {
      await _firebaseService.updateDocument(
        FirebaseCollections.submissions,
        submission.id,
        submission.toJson(),
      );

      _logger.i('Submission updated: ${submission.id}');
      return true;
    } catch (e) {
      _logger.e('Error updating submission: $e');
      return false;
    }
  }

  Future<bool> deleteSubmission(String submissionId) async {
    try {
      await _firebaseService.deleteDocument(
        FirebaseCollections.submissions,
        submissionId,
      );

      _logger.i('Submission deleted: $submissionId');
      return true;
    } catch (e) {
      _logger.e('Error deleting submission: $e');
      return false;
    }
  }

  Future<int> getUserChallengeSubmissionCount(
      String userId, String challengeId) async {
    try {
      final submissions = await _firebaseService.getDocuments(
        FirebaseCollections.submissions,
      );

      final count = submissions
          .where((sub) => sub['userId'] == userId && sub['challengeId'] == challengeId)
          .length;

      return count;
    } catch (e) {
      _logger.e('Error getting submission count: $e');
      return 0;
    }
  }

  Future<double> getUserAverageScore(String userId) async {
    try {
      final submissions = await getUserSubmissions(userId);

      if (submissions.isEmpty) {
        return 0.0;
      }

      final totalScore = submissions.fold<double>(0.0, (sum, sub) => sum + sub.aiScore);
      return totalScore / submissions.length;
    } catch (e) {
      _logger.e('Error calculating average score: $e');
      return 0.0;
    }
  }

  Stream<List<SubmissionModel>> getUserSubmissionsStream(String userId) {
    final stream = _firebaseService.getDocumentsStream(
      FirebaseCollections.submissions,
      whereField: 'userId',
      whereValue: userId,
      orderBy: 'submittedAt',
      descending: true,
    );

    return stream.map((snapshot) {
      return snapshot.docs
          .map((doc) => SubmissionModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }
}
