import 'package:logger/logger.dart';
import '../models/leaderboard_model.dart';
import '../config/constants.dart';
import 'firebase_service.dart';

class LeaderboardSeederService {
  final FirebaseService _firebaseService = FirebaseService();
  final Logger _logger = Logger();

  Future<List<Map<String, dynamic>>> _getRegisteredUsers() async {
    try {
      final docs = await _firebaseService.getDocuments(
        FirebaseCollections.users,
      );
      
      final users = docs
          .where((doc) => doc['role'] == 'student' || doc['role'] == null)
          .toList();
      
      _logger.i('Found ${users.length} registered student users');
      return users;
    } catch (e) {
      _logger.e('Error fetching registered users: $e');
      return [];
    }
  }

  Future<void> seedAllLeaderboards() async {
    try {
      _logger.i('Starting leaderboard seeding...');
      
      final users = await _getRegisteredUsers();
      if (users.isEmpty) {
        _logger.w('No registered users found');
        return;
      }
      
      await seedCompetitionLeaderboard(users);
      await seedChallengeLeaderboard(users);
      await seedLiveQuizLeaderboard(users);
      
      _logger.i('Leaderboard seeding completed successfully!');
    } catch (e) {
      _logger.e('Error seeding leaderboards: $e');
      rethrow;
    }
  }

  Future<void> seedCompetitionLeaderboard(List<Map<String, dynamic>> users) async {
    try {
      _logger.i('Seeding competition leaderboard...');
      
      final leaderboards = <LeaderboardModel>[];
      for (int i = 0; i < users.length; i++) {
        final user = users[i];
        final userId = user['_documentId'] ?? user['id'] ?? '';
        
        if (userId.isEmpty) continue;
        
        final leaderboard = LeaderboardModel(
          id: userId,
          entityId: userId,
          entityType: 'user',
          entityName: user['fullName'] ?? user['name'] ?? 'User ${i + 1}',
          rank: i + 1,
          totalPoints: (1000 - (i * 80)).clamp(100, 1000).toInt(),
          challengesCompleted: (15 - i).clamp(0, 15),
          averageAccuracy: (85.0 - (i * 2)).clamp(0.0, 100.0),
          lastUpdated: DateTime.now(),
          photoUrl: user['photoUrl'] ?? '',
          leaderboardType: 'competition',
        );
        
        leaderboards.add(leaderboard);
      }
      
      for (final lb in leaderboards) {
        await _firebaseService.setDocument(
          FirebaseCollections.leaderboards,
          lb.id,
          lb.toJson(),
          merge: true,
        );
      }
      
      _logger.i('Competition leaderboard seeded with ${leaderboards.length} entries');
    } catch (e) {
      _logger.e('Error seeding competition leaderboard: $e');
      rethrow;
    }
  }

  Future<void> seedChallengeLeaderboard(List<Map<String, dynamic>> users) async {
    try {
      _logger.i('Seeding challenge leaderboard...');
      
      final leaderboards = <LeaderboardModel>[];
      for (int i = 0; i < users.length; i++) {
        final user = users[i];
        final userId = user['_documentId'] ?? user['id'] ?? '';
        
        if (userId.isEmpty) continue;
        
        final leaderboard = LeaderboardModel(
          id: userId,
          entityId: userId,
          entityType: 'user',
          entityName: user['fullName'] ?? user['name'] ?? 'User ${i + 1}',
          rank: i + 1,
          totalPoints: (950 - (i * 75)).clamp(100, 950).toInt(),
          challengesCompleted: (12 - (i ~/ 2)).clamp(0, 12),
          averageAccuracy: (88.0 - (i * 1.5)).clamp(0.0, 100.0),
          lastUpdated: DateTime.now(),
          photoUrl: user['photoUrl'] ?? '',
          leaderboardType: 'challenge',
        );
        
        leaderboards.add(leaderboard);
      }
      
      for (final lb in leaderboards) {
        await _firebaseService.setDocument(
          FirebaseCollections.leaderboards,
          lb.id,
          lb.toJson(),
          merge: true,
        );
      }
      
      _logger.i('Challenge leaderboard seeded with ${leaderboards.length} entries');
    } catch (e) {
      _logger.e('Error seeding challenge leaderboard: $e');
      rethrow;
    }
  }

  Future<void> seedLiveQuizLeaderboard(List<Map<String, dynamic>> users) async {
    try {
      _logger.i('Seeding live quiz leaderboard...');
      
      final leaderboards = <LeaderboardModel>[];
      for (int i = 0; i < users.length; i++) {
        final user = users[i];
        final userId = user['_documentId'] ?? user['id'] ?? '';
        
        if (userId.isEmpty) continue;
        
        final leaderboard = LeaderboardModel(
          id: userId,
          entityId: userId,
          entityType: 'user',
          entityName: user['fullName'] ?? user['name'] ?? 'User ${i + 1}',
          rank: i + 1,
          totalPoints: (850 - (i * 70)).clamp(100, 850).toInt(),
          challengesCompleted: (20 - i).clamp(0, 20),
          averageAccuracy: (82.0 - (i * 1.8)).clamp(0.0, 100.0),
          lastUpdated: DateTime.now(),
          photoUrl: user['photoUrl'] ?? '',
          leaderboardType: 'live_quiz',
        );
        
        leaderboards.add(leaderboard);
      }
      
      for (final lb in leaderboards) {
        await _firebaseService.setDocument(
          FirebaseCollections.leaderboards,
          lb.id,
          lb.toJson(),
          merge: true,
        );
      }
      
      _logger.i('Live quiz leaderboard seeded with ${leaderboards.length} entries');
    } catch (e) {
      _logger.e('Error seeding live quiz leaderboard: $e');
      rethrow;
    }
  }

  Future<void> clearAllLeaderboards() async {
    try {
      _logger.i('Clearing all leaderboards...');
      
      final docs = await _firebaseService.getDocuments(
        FirebaseCollections.leaderboards,
      );
      
      for (final doc in docs) {
        final docId = doc['_documentId'] ?? doc['id'];
        await _firebaseService.deleteDocument(
          FirebaseCollections.leaderboards,
          docId,
        );
      }
      
      _logger.i('All leaderboards cleared');
    } catch (e) {
      _logger.e('Error clearing leaderboards: $e');
      rethrow;
    }
  }
}
