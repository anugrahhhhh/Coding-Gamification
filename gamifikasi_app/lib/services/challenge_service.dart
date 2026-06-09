import 'package:uuid/uuid.dart';
import 'package:logger/logger.dart';
import '../models/challenge_model.dart';
import '../config/constants.dart';
import 'firebase_service.dart';

class ChallengeService {
  final FirebaseService _firebaseService = FirebaseService();
  final Logger _logger = Logger();

  Future<bool> createChallenge(ChallengeModel challenge) async {
    try {
      final newChallenge = challenge.copyWith(
        id: const Uuid().v4(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firebaseService.setDocument(
        FirebaseCollections.challenges,
        newChallenge.id,
        newChallenge.toJson(),
      );

      _logger.i('Challenge created: ${newChallenge.id}');
      return true;
    } catch (e) {
      _logger.e('Error creating challenge: $e');
      return false;
    }
  }

  Future<bool> updateChallenge(ChallengeModel challenge) async {
    try {
      final updatedChallenge = challenge.copyWith(
        updatedAt: DateTime.now(),
      );

      await _firebaseService.updateDocument(
        FirebaseCollections.challenges,
        challenge.id,
        updatedChallenge.toJson(),
      );

      _logger.i('Challenge updated: ${challenge.id}');
      return true;
    } catch (e) {
      _logger.e('Error updating challenge: $e');
      return false;
    }
  }

  Future<bool> deleteChallenge(String challengeId) async {
    try {
      await _firebaseService.deleteDocument(
        FirebaseCollections.challenges,
        challengeId,
      );

      _logger.i('Challenge deleted: $challengeId');
      return true;
    } catch (e) {
      _logger.e('Error deleting challenge: $e');
      return false;
    }
  }

  Future<ChallengeModel?> getChallenge(String challengeId) async {
    try {
      final data = await _firebaseService.getDocument(
        FirebaseCollections.challenges,
        challengeId,
      );

      if (data != null) {
        return ChallengeModel.fromJson(data);
      }
      return null;
    } catch (e) {
      _logger.e('Error getting challenge: $e');
      return null;
    }
  }

  Future<List<ChallengeModel>> getChallenges({
    String? difficulty,
    String? language,
    int? limit,
  }) async {
    try {
      List<Map<String, dynamic>> docs = [];

      if (difficulty != null) {
        docs = await _firebaseService.getDocuments(
          FirebaseCollections.challenges,
          whereField: 'difficulty',
          whereValue: difficulty,
          orderBy: 'createdAt',
          descending: true,
          limit: limit,
        );
      } else if (language != null) {
        docs = await _firebaseService.getDocuments(
          FirebaseCollections.challenges,
          whereField: 'language',
          whereValue: language,
          orderBy: 'createdAt',
          descending: true,
          limit: limit,
        );
      } else {
        docs = await _firebaseService.getDocuments(
          FirebaseCollections.challenges,
          orderBy: 'createdAt',
          descending: true,
          limit: limit,
        );
      }

      return docs.map((doc) => ChallengeModel.fromJson(doc)).toList();
    } catch (e) {
      _logger.e('Error getting challenges: $e');
      return [];
    }
  }

  Future<bool> incrementSubmissionCount(String challengeId) async {
    try {
      await _firebaseService.incrementField(
        FirebaseCollections.challenges,
        challengeId,
        'totalSubmissions',
        1,
      );
      return true;
    } catch (e) {
      _logger.e('Error incrementing submission count: $e');
      return false;
    }
  }

  Future<bool> incrementSuccessfulSubmissionCount(String challengeId) async {
    try {
      await _firebaseService.incrementField(
        FirebaseCollections.challenges,
        challengeId,
        'successfulSubmissions',
        1,
      );
      return true;
    } catch (e) {
      _logger.e('Error incrementing successful submission count: $e');
      return false;
    }
  }

  Stream<List<ChallengeModel>> getChallengesStream() {
    final stream = _firebaseService.getDocumentsStream(
      FirebaseCollections.challenges,
      orderBy: 'createdAt',
      descending: true,
    );

    return stream.map((snapshot) {
      return snapshot.docs
          .map((doc) => ChallengeModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }
}
