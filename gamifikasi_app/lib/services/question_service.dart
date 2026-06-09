import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import '../models/question_model.dart';
import '../config/constants.dart';

class QuestionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Logger _logger = Logger();

  Future<bool> createQuestion(QuestionModel question) async {
    try {
      final docRef = _firestore
          .collection(FirebaseCollections.questions)
          .doc();

      final questionWithId = question.copyWith(id: docRef.id);

      await docRef.set(questionWithId.toJson());
      _logger.i('Question created: ${docRef.id}');
      return true;
    } catch (e) {
      _logger.e('Error creating question: $e');
      return false;
    }
  }

  Future<QuestionModel?> getQuestion(String questionId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseCollections.questions)
          .doc(questionId)
          .get();

      if (doc.exists) {
        return QuestionModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      _logger.e('Error getting question: $e');
      return null;
    }
  }

  Future<List<QuestionModel>> getAllQuestions() async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseCollections.questions)
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => QuestionModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      _logger.e('Error getting all questions: $e');
      return [];
    }
  }

  Future<List<QuestionModel>> getQuestionsBySubject(String subject) async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseCollections.questions)
          .where('subject', isEqualTo: subject)
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => QuestionModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      _logger.e('Error getting questions by subject: $e');
      return [];
    }
  }

  Future<bool> updateQuestion(QuestionModel question) async {
    try {
      await _firestore
          .collection(FirebaseCollections.questions)
          .doc(question.id)
          .update(question.toJson());

      _logger.i('Question updated: ${question.id}');
      return true;
    } catch (e) {
      _logger.e('Error updating question: $e');
      return false;
    }
  }

  Future<bool> deleteQuestion(String questionId) async {
    try {
      await _firestore
          .collection(FirebaseCollections.questions)
          .doc(questionId)
          .delete();

      _logger.i('Question deleted: $questionId');
      return true;
    } catch (e) {
      _logger.e('Error deleting question: $e');
      return false;
    }
  }

  Future<bool> toggleQuestionStatus(String questionId, bool isActive) async {
    try {
      await _firestore
          .collection(FirebaseCollections.questions)
          .doc(questionId)
          .update({'isActive': isActive});

      _logger.i('Question status toggled: $questionId');
      return true;
    } catch (e) {
      _logger.e('Error toggling question status: $e');
      return false;
    }
  }
}
