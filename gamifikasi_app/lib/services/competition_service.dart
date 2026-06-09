import 'package:logger/logger.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/competition_model.dart';
import '../config/constants.dart';
import 'firebase_service.dart';

class CompetitionService {
  final FirebaseService _firebaseService = FirebaseService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Logger _logger = Logger();

  Future<bool> createCompetition(CompetitionModel competition) async {
    try {
      final newCompetition = competition.copyWith(
        id: const Uuid().v4(),
        createdAt: DateTime.now(),
        registeredCount: 0,
      );

      await _firebaseService.setDocument(
        FirebaseCollections.competitions,
        newCompetition.id,
        newCompetition.toJson(),
      );

      _logger.i('Competition created: ${newCompetition.id}');
      return true;
    } catch (e) {
      _logger.e('Error creating competition: $e');
      return false;
    }
  }

  Future<bool> registerUserForCompetition({
    required String competitionId,
    required String userId,
  }) async {
    try {
      final competition = await getCompetition(competitionId);
      if (competition == null) {
        _logger.e('Competition not found: $competitionId');
        return false;
      }

      if (competition.registeredCount >= competition.quota) {
        _logger.w('Competition is full: $competitionId');
        return false;
      }

      final isAlreadyRegistered = competition.registeredUsers.contains(userId);
      if (isAlreadyRegistered) {
        _logger.w('User already registered: $competitionId - $userId');
        return false;
      }

      await _firebaseService.addToArray(
        FirebaseCollections.competitions,
        competitionId,
        'registeredUsers',
        userId,
      );

      await _firebaseService.incrementField(
        FirebaseCollections.competitions,
        competitionId,
        'registeredCount',
        1,
      );

      _logger.i('User registered for competition: $competitionId - $userId');
      return true;
    } catch (e) {
      _logger.e('Error registering user for competition: $e');
      return false;
    }
  }

  Future<bool> registerGroupForCompetition({
    required String competitionId,
    required String groupId,
  }) async {
    try {
      final competition = await getCompetition(competitionId);
      if (competition == null) {
        _logger.e('Competition not found: $competitionId');
        return false;
      }

      if (competition.registeredCount >= competition.quota) {
        _logger.w('Competition is full: $competitionId');
        return false;
      }

      final isAlreadyRegistered = competition.registeredGroups.contains(groupId);
      if (isAlreadyRegistered) {
        _logger.w('Group already registered: $competitionId - $groupId');
        return false;
      }

      await _firebaseService.addToArray(
        FirebaseCollections.competitions,
        competitionId,
        'registeredGroups',
        groupId,
      );

      await _firebaseService.incrementField(
        FirebaseCollections.competitions,
        competitionId,
        'registeredCount',
        1,
      );

      _logger.i('Group registered for competition: $competitionId - $groupId');
      return true;
    } catch (e) {
      _logger.e('Error registering group for competition: $e');
      return false;
    }
  }

  Future<bool> unregisterUserFromCompetition({
    required String competitionId,
    required String userId,
  }) async {
    try {
      await _firebaseService.removeFromArray(
        FirebaseCollections.competitions,
        competitionId,
        'registeredUsers',
        userId,
      );

      await _firebaseService.incrementField(
        FirebaseCollections.competitions,
        competitionId,
        'registeredCount',
        -1,
      );

      _logger.i('User unregistered from competition: $competitionId - $userId');
      return true;
    } catch (e) {
      _logger.e('Error unregistering user from competition: $e');
      return false;
    }
  }

  Future<bool> unregisterGroupFromCompetition({
    required String competitionId,
    required String groupId,
  }) async {
    try {
      await _firebaseService.removeFromArray(
        FirebaseCollections.competitions,
        competitionId,
        'registeredGroups',
        groupId,
      );

      await _firebaseService.incrementField(
        FirebaseCollections.competitions,
        competitionId,
        'registeredCount',
        -1,
      );

      _logger.i('Group unregistered from competition: $competitionId - $groupId');
      return true;
    } catch (e) {
      _logger.e('Error unregistering group from competition: $e');
      return false;
    }
  }

  Future<CompetitionModel?> getCompetition(String competitionId) async {
    try {
      final data = await _firebaseService.getDocument(
        FirebaseCollections.competitions,
        competitionId,
      );

      if (data != null) {
        return CompetitionModel.fromJson(data);
      }
      return null;
    } catch (e) {
      _logger.e('Error getting competition: $e');
      return null;
    }
  }

  Future<List<CompetitionModel>> getCompetitions({
    String? status,
    int? limit,
  }) async {
    try {
      List<Map<String, dynamic>> docs = [];

      if (status != null) {
        docs = await _firebaseService.getDocuments(
          FirebaseCollections.competitions,
          whereField: 'status',
          whereValue: status,
          orderBy: 'startDate',
          descending: false,
          limit: limit,
        );
      } else {
        docs = await _firebaseService.getDocuments(
          FirebaseCollections.competitions,
          orderBy: 'startDate',
          descending: false,
          limit: limit,
        );
      }

      return docs.map((doc) => CompetitionModel.fromJson(doc)).toList();
    } catch (e) {
      _logger.e('Error getting competitions: $e');
      return [];
    }
  }

  Future<List<CompetitionModel>> getUserCompetitions(String userId) async {
    try {
      final competitions = await _firebaseService.getDocuments(
        FirebaseCollections.competitions,
      );

      return competitions
          .where((doc) {
            final competition = CompetitionModel.fromJson(doc);
            return competition.registeredUsers.contains(userId);
          })
          .map((doc) => CompetitionModel.fromJson(doc))
          .toList();
    } catch (e) {
      _logger.e('Error getting user competitions: $e');
      return [];
    }
  }

  Future<bool> updateCompetition(CompetitionModel competition) async {
    try {
      await _firebaseService.updateDocument(
        FirebaseCollections.competitions,
        competition.id,
        competition.toJson(),
      );

      _logger.i('Competition updated: ${competition.id}');
      return true;
    } catch (e) {
      _logger.e('Error updating competition: $e');
      return false;
    }
  }

  Future<bool> deleteCompetition(String competitionId) async {
    try {
      await _firebaseService.deleteDocument(
        FirebaseCollections.competitions,
        competitionId,
      );

      _logger.i('Competition deleted: $competitionId');
      return true;
    } catch (e) {
      _logger.e('Error deleting competition: $e');
      return false;
    }
  }

  Future<bool> isUserRegistered(
      String competitionId, String userId) async {
    try {
      final competition = await getCompetition(competitionId);
      return competition?.registeredUsers.contains(userId) ?? false;
    } catch (e) {
      _logger.e('Error checking user registration: $e');
      return false;
    }
  }

  Future<bool> hasQuotaAvailable(String competitionId) async {
    try {
      final competition = await getCompetition(competitionId);
      if (competition == null) return false;
      return competition.registeredCount < competition.quota;
    } catch (e) {
      _logger.e('Error checking quota availability: $e');
      return false;
    }
  }

  Stream<List<CompetitionModel>> getCompetitionsStream() {
    final stream = _firebaseService.getDocumentsStream(
      FirebaseCollections.competitions,
      orderBy: 'startDate',
      descending: false,
    );

    return stream.map((snapshot) {
      return snapshot.docs
          .map((doc) => CompetitionModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  Future<bool> addChallengeToCompetition({
    required String competitionId,
    required String challengeId,
  }) async {
    return addQuestionToCompetition(
      competitionId: competitionId,
      questionId: challengeId,
    );
  }

  Future<bool> removeChallengeFromCompetition({
    required String competitionId,
    required String challengeId,
  }) async {
    return removeQuestionFromCompetition(
      competitionId: competitionId,
      questionId: challengeId,
    );
  }

  Future<bool> addQuestionToCompetition({
    required String competitionId,
    required String questionId,
  }) async {
    try {
      final competition = await getCompetition(competitionId);
      if (competition == null) {
        _logger.e('Competition not found: $competitionId');
        return false;
      }

      if (competition.questionIds.contains(questionId)) {
        _logger.w('Question already added to competition: $competitionId - $questionId');
        return false;
      }

      await _firebaseService.addToArray(
        FirebaseCollections.competitions,
        competitionId,
        'questionIds',
        questionId,
      );

      _logger.i('Question added to competition: $competitionId - $questionId');
      return true;
    } catch (e) {
      _logger.e('Error adding question to competition: $e');
      return false;
    }
  }

  Future<bool> removeQuestionFromCompetition({
    required String competitionId,
    required String questionId,
  }) async {
    try {
      await _firebaseService.removeFromArray(
        FirebaseCollections.competitions,
        competitionId,
        'questionIds',
        questionId,
      );

      _logger.i('Question removed from competition: $competitionId - $questionId');
      return true;
    } catch (e) {
      _logger.e('Error removing question from competition: $e');
      return false;
    }
  }

  Future<bool> submitCompetitionResponse(CompetitionResponse response) async {
    try {
      final responseWithId = response.copyWith(id: const Uuid().v4());
      
      await _firebaseService.setDocument(
        'competition_responses',
        responseWithId.id,
        responseWithId.toJson(),
      );

      _logger.i('Competition response submitted: ${responseWithId.id}');
      return true;
    } catch (e) {
      _logger.e('Error submitting competition response: $e');
      return false;
    }
  }

}
