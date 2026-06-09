import 'package:uuid/uuid.dart';
import 'package:logger/logger.dart';
import '../models/activity_history_model.dart';
import 'firebase_service.dart';

export '../models/activity_history_model.dart' show UserActivityStats;

class ActivityHistoryService {
  final FirebaseService _firebaseService = FirebaseService();
  final Logger _logger = Logger();

  Future<bool> recordActivity({
    required String userId,
    required String activityType,
    required String activityName,
    required String category,
    required double aiScore,
    required int pointsEarned,
    required String feedback,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final activity = ActivityHistoryModel(
        id: const Uuid().v4(),
        userId: userId,
        activityType: activityType,
        activityName: activityName,
        category: category,
        aiScore: aiScore,
        pointsEarned: pointsEarned,
        submittedAt: DateTime.now(),
        feedback: feedback,
        metadata: metadata ?? {},
      );

      await _firebaseService.setDocument(
        'activityHistory',
        activity.id,
        activity.toJson(),
      );

      _logger.i('Activity recorded: ${activity.id} for user: $userId');
      return true;
    } catch (e) {
      _logger.e('Error recording activity: $e');
      return false;
    }
  }

  Future<List<ActivityHistoryModel>> getUserActivityHistory(String userId) async {
    try {
      final docs = await _firebaseService.queryDocuments(
        'activityHistory',
        'userId',
        userId,
      );

      final activities = docs
          .map((doc) => ActivityHistoryModel.fromJson(doc))
          .toList();

      activities.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));

      return activities;
    } catch (e) {
      _logger.e('Error getting user activity history: $e');
      return [];
    }
  }

  Future<List<ActivityHistoryModel>> getUserActivityHistoryByCategory(
    String userId,
    String category,
  ) async {
    try {
      final allActivities = await getUserActivityHistory(userId);
      return allActivities
          .where((activity) => activity.category == category)
          .toList();
    } catch (e) {
      _logger.e('Error getting activity history by category: $e');
      return [];
    }
  }

  Future<UserActivityStats> getUserActivityStats(String userId) async {
    try {
      final activities = await getUserActivityHistory(userId);
      return UserActivityStats.fromActivityList(userId, activities);
    } catch (e) {
      _logger.e('Error calculating user activity stats: $e');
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
  }

  Future<int> getPointsEarnedInPeriod(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final activities = await getUserActivityHistory(userId);
      return activities
          .where((activity) =>
              activity.submittedAt.isAfter(startDate) &&
              activity.submittedAt.isBefore(endDate))
          .fold<int>(0, (sum, activity) => sum + activity.pointsEarned);
    } catch (e) {
      _logger.e('Error calculating points earned in period: $e');
      return 0;
    }
  }

  Future<List<ActivityHistoryModel>> getTopActivities(
    String userId, {
    int limit = 10,
  }) async {
    try {
      final activities = await getUserActivityHistory(userId);
      activities.sort((a, b) => b.pointsEarned.compareTo(a.pointsEarned));
      return activities.take(limit).toList();
    } catch (e) {
      _logger.e('Error getting top activities: $e');
      return [];
    }
  }

  Future<Map<String, int>> getPointsBreakdownByCategory(String userId) async {
    try {
      final stats = await getUserActivityStats(userId);
      return stats.pointsByCategory;
    } catch (e) {
      _logger.e('Error getting points breakdown: $e');
      return {};
    }
  }

  Stream<List<ActivityHistoryModel>> getUserActivityHistoryStream(String userId) {
    try {
      final stream = _firebaseService.getDocumentsStream(
        'activityHistory',
        whereField: 'userId',
        whereValue: userId,
        orderBy: 'submittedAt',
        descending: true,
      );

      return stream.map((snapshot) {
        return snapshot.docs
            .map((doc) => ActivityHistoryModel.fromJson(doc.data() as Map<String, dynamic>))
            .toList();
      });
    } catch (e) {
      _logger.e('Error getting activity history stream: $e');
      return Stream.value([]);
    }
  }
}
