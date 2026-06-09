import 'package:logger/logger.dart';
import 'ai_analysis_service.dart';
import 'auth_service.dart';
import 'firebase_service.dart';
import 'leaderboard_updater_service.dart';

class ScoringResult {
  final double aiScore;
  final int pointsEarned;
  final String feedback;
  final String category;
  final DateTime submittedAt;
  final String submissionType;

  ScoringResult({
    required this.aiScore,
    required this.pointsEarned,
    required this.feedback,
    required this.category,
    required this.submittedAt,
    required this.submissionType,
  });

  Map<String, dynamic> toJson() => {
    'aiScore': aiScore,
    'pointsEarned': pointsEarned,
    'feedback': feedback,
    'category': category,
    'submittedAt': submittedAt.toIso8601String(),
    'submissionType': submissionType,
  };
}

class ScoringService {
  final AIAnalysisService _aiService = AIAnalysisService();
  final AuthService _authService = AuthService();
  final FirebaseService _firebaseService = FirebaseService();
  final LeaderboardUpdaterService _leaderboardUpdaterService = LeaderboardUpdaterService();
  final Logger _logger = Logger();

  Future<ScoringResult?> evaluateChallengeSubmission({
    required String userId,
    required String challengeId,
    required String userAnswer,
    required String expectedAnswer,
    required int maxPoints,
    required String challengeTitle,
  }) async {
    try {
      final aiScore = await _aiService.analyzeAnswer(
        userAnswer: userAnswer,
        expectedAnswer: expectedAnswer,
      );

      final pointsEarned = _aiService.calculatePoints(
        aiScore: aiScore,
        maxPoints: maxPoints,
      );

      final feedback = _aiService.generateFeedback(aiScore);

      final result = ScoringResult(
        aiScore: aiScore,
        pointsEarned: pointsEarned,
        feedback: feedback,
        category: 'Tantangan',
        submittedAt: DateTime.now(),
        submissionType: 'challenge',
      );

      await _authService.updateUserPoints(
        userId: userId,
        points: pointsEarned,
      );

      _logger.i('Challenge $challengeId evaluated: ${aiScore * 100}%, $pointsEarned points awarded');
      return result;
    } catch (e) {
      _logger.e('Error evaluating challenge: $e');
      return null;
    }
  }

  Future<ScoringResult?> evaluateCompetitionSubmission({
    required String userId,
    required String competitionId,
    required String userAnswer,
    required String expectedAnswer,
    required int maxPoints,
    required String competitionTitle,
    String? groupId,
  }) async {
    try {
      final aiScore = await _aiService.analyzeAnswer(
        userAnswer: userAnswer,
        expectedAnswer: expectedAnswer,
      );

      final pointsEarned = _aiService.calculatePoints(
        aiScore: aiScore,
        maxPoints: maxPoints,
      );

      final feedback = _aiService.generateFeedback(aiScore);

      final result = ScoringResult(
        aiScore: aiScore,
        pointsEarned: pointsEarned,
        feedback: feedback,
        category: 'Kompetisi',
        submittedAt: DateTime.now(),
        submissionType: 'competition',
      );

      await _authService.updateUserPoints(
        userId: userId,
        points: pointsEarned,
      );

      final userData = await _firebaseService.getDocument(
        'users',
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
        submissionType: 'competition',
        groupId: groupId,
      );

      _logger.i('Competition $competitionId evaluated: ${aiScore * 100}%, $pointsEarned points awarded');
      return result;
    } catch (e) {
      _logger.e('Error evaluating competition submission: $e');
      return null;
    }
  }

  Future<ScoringResult?> evaluateLiveQuizEssay({
    required String userId,
    required String quizId,
    required String userAnswer,
    required String expectedAnswer,
    required int maxPoints,
    required String quizTitle,
    required String questionId,
    String? groupId,
  }) async {
    try {
      final aiScore = await _aiService.analyzeAnswer(
        userAnswer: userAnswer,
        expectedAnswer: expectedAnswer,
      );

      final pointsEarned = _aiService.calculatePoints(
        aiScore: aiScore,
        maxPoints: maxPoints,
      );

      final feedback = _aiService.generateFeedback(aiScore);

      final result = ScoringResult(
        aiScore: aiScore,
        pointsEarned: pointsEarned,
        feedback: feedback,
        category: 'Cerdas Cermat',
        submittedAt: DateTime.now(),
        submissionType: 'live_quiz_essay',
      );

      await _authService.updateUserPoints(
        userId: userId,
        points: pointsEarned,
      );

      final userData = await _firebaseService.getDocument(
        'users',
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
        submissionType: 'live_quiz_essay',
        groupId: groupId,
      );

      _logger.i('Live Quiz $quizId essay evaluated: ${aiScore * 100}%, $pointsEarned points awarded');
      return result;
    } catch (e) {
      _logger.e('Error evaluating live quiz essay: $e');
      return null;
    }
  }

  int getScorePercentage(double aiScore) {
    return (aiScore * 100).round();
  }

  String getScoreCategory(double aiScore) {
    if (aiScore >= 0.95) return 'Sempurna';
    if (aiScore >= 0.80) return 'Baik';
    if (aiScore >= 0.70) return 'Cukup Baik';
    if (aiScore >= 0.50) return 'Cukup';
    if (aiScore >= 0.10) return 'Kurang';
    return 'Kurang Memuaskan';
  }

  bool isPassingScore(double aiScore) {
    return aiScore >= 0.10;
  }

  bool isFullScoreAchieved(double aiScore) {
    return aiScore > 0.80;
  }
}
