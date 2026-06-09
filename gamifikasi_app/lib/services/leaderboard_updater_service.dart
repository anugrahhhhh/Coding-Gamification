import 'package:logger/logger.dart';
import '../models/leaderboard_model.dart';
import '../config/constants.dart';
import 'firebase_service.dart';

class LeaderboardUpdaterService {
  final FirebaseService _firebaseService = FirebaseService();
  final Logger _logger = Logger();

  Future<void> updateLeaderboardOnSubmission({
    required String userId,
    required String userName,
    required String photoUrl,
    required int pointsEarned,
    required double aiScore,
    required String submissionType,
    String? groupId,
  }) async {
    try {
      final leaderboardType = _mapSubmissionTypeToLeaderboardType(submissionType);
      
      await _updateIndividualLeaderboard(
        userId: userId,
        userName: userName,
        photoUrl: photoUrl,
        pointsEarned: pointsEarned,
        aiScore: aiScore,
        leaderboardType: leaderboardType,
      );

      if (groupId != null && groupId.isNotEmpty) {
        await _updateGroupLeaderboard(
          groupId: groupId,
          pointsEarned: pointsEarned,
          aiScore: aiScore,
          leaderboardType: leaderboardType,
        );
      }

      _logger.i('Leaderboard updated for user $userId with type: $leaderboardType');
    } catch (e) {
      _logger.e('Error updating leaderboard: $e');
    }
  }

  String _mapSubmissionTypeToLeaderboardType(String submissionType) {
    switch (submissionType) {
      case 'challenge':
        return 'challenge';
      case 'competition':
        return 'competition';
      case 'live_quiz_essay':
      case 'live_quiz':
        return 'live_quiz';
      default:
        return 'challenge';
    }
  }

  Future<void> _updateIndividualLeaderboard({
    required String userId,
    required String userName,
    required String photoUrl,
    required int pointsEarned,
    required double aiScore,
    required String leaderboardType,
  }) async {
    try {
      final docId = '${userId}_$leaderboardType';
      
      final existingDoc = await _firebaseService.getDocument(
        FirebaseCollections.leaderboards,
        docId,
      );

      int newTotalPoints = pointsEarned;
      int newChallengesCompleted = 1;
      double newAverageAccuracy = aiScore;

      if (existingDoc != null) {
        final existing = LeaderboardModel.fromJson(existingDoc);
        newTotalPoints = existing.totalPoints + pointsEarned;
        newChallengesCompleted = existing.challengesCompleted + 1;
        newAverageAccuracy = (existing.averageAccuracy * existing.challengesCompleted + aiScore) /
            newChallengesCompleted;
      }

      final leaderboard = LeaderboardModel(
        id: docId,
        entityId: userId,
        entityType: 'user',
        entityName: userName,
        rank: 0,
        totalPoints: newTotalPoints,
        challengesCompleted: newChallengesCompleted,
        averageAccuracy: newAverageAccuracy.clamp(0.0, 100.0),
        lastUpdated: DateTime.now(),
        photoUrl: photoUrl,
        leaderboardType: leaderboardType,
      );

      await _firebaseService.setDocument(
        FirebaseCollections.leaderboards,
        docId,
        leaderboard.toJson(),
      );

      _logger.i('Individual leaderboard updated: $docId');
    } catch (e) {
      _logger.e('Error updating individual leaderboard: $e');
    }
  }

  Future<void> _updateGroupLeaderboard({
    required String groupId,
    required int pointsEarned,
    required double aiScore,
    required String leaderboardType,
  }) async {
    try {
      final groupData = await _firebaseService.getDocument(
        'groups',
        groupId,
      );

      if (groupData == null) {
        _logger.w('Group not found: $groupId');
        return;
      }

      final groupName = groupData['name'] ?? 'Group $groupId';
      final docId = 'group_${groupId}_$leaderboardType';

      final existingDoc = await _firebaseService.getDocument(
        FirebaseCollections.leaderboards,
        docId,
      );

      int newTotalPoints = pointsEarned;
      int newChallengesCompleted = 1;
      double newAverageAccuracy = aiScore;

      if (existingDoc != null) {
        final existing = LeaderboardModel.fromJson(existingDoc);
        newTotalPoints = existing.totalPoints + pointsEarned;
        newChallengesCompleted = existing.challengesCompleted + 1;
        newAverageAccuracy = (existing.averageAccuracy * existing.challengesCompleted + aiScore) /
            newChallengesCompleted;
      }

      final leaderboard = LeaderboardModel(
        id: docId,
        entityId: groupId,
        entityType: 'group',
        entityName: groupName,
        rank: 0,
        totalPoints: newTotalPoints,
        challengesCompleted: newChallengesCompleted,
        averageAccuracy: newAverageAccuracy.clamp(0.0, 100.0),
        lastUpdated: DateTime.now(),
        photoUrl: '',
        leaderboardType: leaderboardType,
      );

      await _firebaseService.setDocument(
        FirebaseCollections.leaderboards,
        docId,
        leaderboard.toJson(),
      );

      _logger.i('Group leaderboard updated: $docId');
    } catch (e) {
      _logger.e('Error updating group leaderboard: $e');
    }
  }
}
