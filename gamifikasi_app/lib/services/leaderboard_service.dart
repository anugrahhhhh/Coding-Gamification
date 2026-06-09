import 'package:logger/logger.dart';
import '../models/leaderboard_model.dart';
import '../config/constants.dart';
import 'firebase_service.dart';
import 'submission_service.dart';

class LeaderboardService {
  final FirebaseService _firebaseService = FirebaseService();
  final SubmissionService _submissionService = SubmissionService();
  final Logger _logger = Logger();

  Future<bool> updateUserLeaderboard({
    required String userId,
    required String userName,
    required String photoUrl,
    required int totalPoints,
    required int challengesCompleted,
    String leaderboardType = 'overall',
  }) async {
    try {
      final averageAccuracy =
          await _submissionService.getUserAverageScore(userId);

      final leaderboard = LeaderboardModel(
        id: userId,
        entityId: userId,
        entityType: 'user',
        entityName: userName,
        rank: 0,
        totalPoints: totalPoints,
        challengesCompleted: challengesCompleted,
        averageAccuracy: averageAccuracy,
        lastUpdated: DateTime.now(),
        photoUrl: photoUrl,
        leaderboardType: leaderboardType,
      );

      await _firebaseService.setDocument(
        FirebaseCollections.leaderboards,
        userId,
        leaderboard.toJson(),
        merge: true,
      );

      _logger.i('User leaderboard updated: $userId');
      return true;
    } catch (e) {
      _logger.e('Error updating user leaderboard: $e');
      return false;
    }
  }

  Future<bool> updateGroupLeaderboard({
    required String groupId,
    required String groupName,
    required int totalPoints,
    required int challengesCompleted,
  }) async {
    try {
      final leaderboard = LeaderboardModel(
        id: groupId,
        entityId: groupId,
        entityType: 'group',
        entityName: groupName,
        rank: 0,
        totalPoints: totalPoints,
        challengesCompleted: challengesCompleted,
        averageAccuracy: 0.0,
        lastUpdated: DateTime.now(),
        photoUrl: '',
      );

      await _firebaseService.setDocument(
        FirebaseCollections.leaderboards,
        'group_$groupId',
        leaderboard.toJson(),
        merge: true,
      );

      _logger.i('Group leaderboard updated: $groupId');
      return true;
    } catch (e) {
      _logger.e('Error updating group leaderboard: $e');
      return false;
    }
  }

  Future<List<LeaderboardModel>> getIndividualLeaderboard({int? limit}) async {
    try {
      final docs = await _firebaseService.getDocuments(
        FirebaseCollections.leaderboards,
        orderBy: 'totalPoints',
        descending: true,
        limit: limit,
      );

      final leaderboards = <LeaderboardModel>[];
      for (final doc in docs) {
        final lb = LeaderboardModel.fromJson(doc);
        
        if (lb.entityType == 'user' || lb.entityType.isEmpty) {
          leaderboards.add(lb);
        }
      }

      for (int i = 0; i < leaderboards.length; i++) {
        leaderboards[i] = leaderboards[i].copyWith(rank: i + 1);
      }

      return leaderboards;
    } catch (e) {
      _logger.e('Error getting individual leaderboard: $e');
      return [];
    }
  }

  Future<List<LeaderboardModel>> getGroupLeaderboard({int? limit}) async {
    try {
      final docs = await _firebaseService.getDocuments(
        FirebaseCollections.leaderboards,
        orderBy: 'totalPoints',
        descending: true,
        limit: limit,
      );

      final leaderboards = docs
          .map((doc) => LeaderboardModel.fromJson(doc))
          .where((lb) => lb.entityType == 'group')
          .toList();

      for (int i = 0; i < leaderboards.length; i++) {
        leaderboards[i] = leaderboards[i].copyWith(rank: i + 1);
      }

      return leaderboards;
    } catch (e) {
      _logger.e('Error getting group leaderboard: $e');
      return [];
    }
  }

  Future<LeaderboardModel?> getUserLeaderboardEntry(String userId) async {
    try {
      final data = await _firebaseService.getDocument(
        FirebaseCollections.leaderboards,
        userId,
      );

      if (data != null) {
        return LeaderboardModel.fromJson(data);
      }
      return null;
    } catch (e) {
      _logger.e('Error getting user leaderboard entry: $e');
      return null;
    }
  }

  Future<LeaderboardModel?> getGroupLeaderboardEntry(String groupId) async {
    try {
      final data = await _firebaseService.getDocument(
        FirebaseCollections.leaderboards,
        'group_$groupId',
      );

      if (data != null) {
        return LeaderboardModel.fromJson(data);
      }
      return null;
    } catch (e) {
      _logger.e('Error getting group leaderboard entry: $e');
      return null;
    }
  }

  Stream<List<LeaderboardModel>> getIndividualLeaderboardStream() {
    final stream = _firebaseService.getDocumentsStream(
      FirebaseCollections.leaderboards,
      orderBy: 'totalPoints',
      descending: true,
      limit: 100,
    );

    return stream.map((snapshot) {
      final leaderboards = <LeaderboardModel>[];
      
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final lb = LeaderboardModel.fromJson(data);
        
        if (lb.entityType == 'user' || lb.entityType.isEmpty) {
          leaderboards.add(lb);
        }
      }
      
      return leaderboards;
    });
  }

  Stream<List<LeaderboardModel>> getGroupLeaderboardStream() {
    final stream = _firebaseService.getDocumentsStream(
      FirebaseCollections.leaderboards,
      orderBy: 'totalPoints',
      descending: true,
      limit: 100,
    );

    return stream.map((snapshot) {
      return snapshot.docs
          .map((doc) => LeaderboardModel.fromJson(doc.data() as Map<String, dynamic>))
          .where((lb) => lb.entityType == 'group')
          .toList();
    });
  }

  Future<void> initializeUserLeaderboard({
    required String userId,
    required String userName,
    required String photoUrl,
  }) async {
    try {
      final existingEntry = await getUserLeaderboardEntry(userId);
      
      if (existingEntry == null) {
        await updateUserLeaderboard(
          userId: userId,
          userName: userName,
          photoUrl: photoUrl,
          totalPoints: 0,
          challengesCompleted: 0,
        );
      }
    } catch (e) {
      _logger.e('Error initializing user leaderboard: $e');
      rethrow;
    }
  }

  Future<List<LeaderboardModel>> getLeaderboardByType(String type, {int? limit}) async {
    try {
      final docs = await _firebaseService.getDocuments(
        FirebaseCollections.leaderboards,
        orderBy: 'totalPoints',
        descending: true,
        limit: limit,
      );

      final leaderboards = docs
          .map((doc) => LeaderboardModel.fromJson(doc))
          .where((lb) => lb.leaderboardType == type)
          .toList();

      for (int i = 0; i < leaderboards.length; i++) {
        leaderboards[i] = leaderboards[i].copyWith(rank: i + 1);
      }

      return leaderboards;
    } catch (e) {
      _logger.e('Error getting leaderboard by type ($type): $e');
      return [];
    }
  }

  Stream<List<LeaderboardModel>> getLeaderboardByTypeStream(String type) {
    final stream = _firebaseService.getDocumentsStream(
      FirebaseCollections.leaderboards,
      orderBy: 'totalPoints',
      descending: true,
      limit: 100,
    );

    return stream.map((snapshot) {
      final leaderboards = snapshot.docs
          .map((doc) => LeaderboardModel.fromJson(doc.data() as Map<String, dynamic>))
          .where((lb) => lb.leaderboardType == type)
          .toList();

      for (int i = 0; i < leaderboards.length; i++) {
        leaderboards[i] = leaderboards[i].copyWith(rank: i + 1);
      }

      return leaderboards;
    });
  }
}
