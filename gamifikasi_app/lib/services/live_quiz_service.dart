import 'package:uuid/uuid.dart';
import 'package:logger/logger.dart';
import '../models/live_quiz_model.dart';
import '../config/constants.dart';
import 'firebase_service.dart';
import 'leaderboard_updater_service.dart';
import 'auth_service.dart';

class LiveQuizService {
  final FirebaseService _firebaseService = FirebaseService();
  final LeaderboardUpdaterService _leaderboardUpdaterService = LeaderboardUpdaterService();
  final AuthService _authService = AuthService();
  final Logger _logger = Logger();

  Future<bool> createLiveQuiz(LiveQuizModel quiz) async {
    try {
      final newQuiz = quiz.copyWith(
        id: const Uuid().v4(),
        createdAt: DateTime.now(),
      );

      await _firebaseService.setDocument(
        FirebaseCollections.liveQuizzes,
        newQuiz.id,
        newQuiz.toJson(),
      );

      _logger.i('Live quiz created: ${newQuiz.id}');
      return true;
    } catch (e) {
      _logger.e('Error creating live quiz: $e');
      return false;
    }
  }

  Future<bool> updateLiveQuiz(LiveQuizModel quiz) async {
    try {
      await _firebaseService.updateDocument(
        FirebaseCollections.liveQuizzes,
        quiz.id,
        quiz.toJson(),
      );

      _logger.i('Live quiz updated: ${quiz.id}');
      return true;
    } catch (e) {
      _logger.e('Error updating live quiz: $e');
      return false;
    }
  }

  Future<bool> publishLiveQuiz(String quizId) async {
    try {
      await _firebaseService.updateDocument(
        FirebaseCollections.liveQuizzes,
        quizId,
        {'isPublished': true, 'isActive': true},
      );

      _logger.i('Live quiz published: $quizId');
      return true;
    } catch (e) {
      _logger.e('Error publishing live quiz: $e');
      return false;
    }
  }

  Future<bool> endLiveQuiz(String quizId) async {
    try {
      await _firebaseService.updateDocument(
        FirebaseCollections.liveQuizzes,
        quizId,
        {'isActive': false, 'endTime': DateTime.now()},
      );

      _logger.i('Live quiz ended: $quizId');
      return true;
    } catch (e) {
      _logger.e('Error ending live quiz: $e');
      return false;
    }
  }

  Future<LiveQuizModel?> getLiveQuiz(String quizId) async {
    try {
      final doc = await _firebaseService.getDocument(
        FirebaseCollections.liveQuizzes,
        quizId,
      );

      if (doc == null) return null;
      return LiveQuizModel.fromJson(doc);
    } catch (e) {
      _logger.e('Error getting live quiz: $e');
      return null;
    }
  }

  Future<List<LiveQuizModel>> getAllLiveQuizzes() async {
    try {
      final docs = await _firebaseService.getDocuments(
        FirebaseCollections.liveQuizzes,
      );

      final quizzes = docs.map((doc) => LiveQuizModel.fromJson(doc)).toList();
      quizzes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return quizzes;
    } catch (e) {
      _logger.e('Error getting all live quizzes: $e');
      return [];
    }
  }

  Future<List<LiveQuizModel>> getActiveLiveQuizzes() async {
    try {
      final docs = await _firebaseService.queryDocuments(
        FirebaseCollections.liveQuizzes,
        'isActive',
        true,
      );

      return docs.map((doc) => LiveQuizModel.fromJson(doc)).toList();
    } catch (e) {
      _logger.e('Error getting active live quizzes: $e');
      return [];
    }
  }

  Future<bool> submitResponse(LiveQuizResponse response) async {
    try {
      final newResponse = response.copyWith(id: const Uuid().v4());

      await _firebaseService.setDocument(
        FirebaseCollections.liveQuizResponses,
        newResponse.id,
        newResponse.toJson(),
      );

      await _authService.updateUserPoints(
        userId: response.respondentId,
        points: response.totalScore,
      );

      final userData = await _firebaseService.getDocument(
        FirebaseCollections.users,
        response.respondentId,
      );
      final userName = userData?['fullName'] ?? userData?['name'] ?? 'User';
      final photoUrl = userData?['photoUrl'] ?? '';

      final aiScore = response.accuracy / 100.0;
      
      await _leaderboardUpdaterService.updateLeaderboardOnSubmission(
        userId: response.respondentId,
        userName: userName,
        photoUrl: photoUrl,
        pointsEarned: response.totalScore,
        aiScore: aiScore,
        submissionType: 'live_quiz',
        groupId: response.groupId,
      );

      _logger.i('Response submitted: ${newResponse.id}');
      return true;
    } catch (e) {
      _logger.e('Error submitting response: $e');
      return false;
    }
  }

  Future<List<LiveQuizResponse>> getQuizResponses(String quizId) async {
    try {
      final docs = await _firebaseService.queryDocuments(
        FirebaseCollections.liveQuizResponses,
        'quizId',
        quizId,
      );

      return docs.map((doc) => LiveQuizResponse.fromJson(doc)).toList();
    } catch (e) {
      _logger.e('Error getting quiz responses: $e');
      return [];
    }
  }

  Future<List<LiveQuizResponse>> getUserResponses(String userId) async {
    try {
      final docs = await _firebaseService.queryDocuments(
        FirebaseCollections.liveQuizResponses,
        'respondentId',
        userId,
      );

      return docs.map((doc) => LiveQuizResponse.fromJson(doc)).toList();
    } catch (e) {
      _logger.e('Error getting user responses: $e');
      return [];
    }
  }

  Future<bool> deleteLiveQuiz(String quizId) async {
    try {
      await _firebaseService.deleteDocument(
        FirebaseCollections.liveQuizzes,
        quizId,
      );

      _logger.i('Live quiz deleted: $quizId');
      return true;
    } catch (e) {
      _logger.e('Error deleting live quiz: $e');
      return false;
    }
  }
}

extension on LiveQuizResponse {
  LiveQuizResponse copyWith({
    String? id,
    String? quizId,
    String? respondentId,
    String? respondentName,
    String? respondentType,
    String? groupId,
    List<QuestionResponse>? responses,
    int? totalScore,
    double? accuracy,
    DateTime? startTime,
    DateTime? endTime,
    int? timeSpentSeconds,
    bool? isCompleted,
  }) {
    return LiveQuizResponse(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      respondentId: respondentId ?? this.respondentId,
      respondentName: respondentName ?? this.respondentName,
      respondentType: respondentType ?? this.respondentType,
      groupId: groupId ?? this.groupId,
      responses: responses ?? this.responses,
      totalScore: totalScore ?? this.totalScore,
      accuracy: accuracy ?? this.accuracy,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      timeSpentSeconds: timeSpentSeconds ?? this.timeSpentSeconds,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
