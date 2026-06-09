import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../services/question_service.dart';

class QuestionProvider with ChangeNotifier {
  final QuestionService _questionService = QuestionService();

  List<QuestionModel> _questions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<QuestionModel> get questions => _questions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadQuestions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _questions = await _questionService.getAllQuestions();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadQuestionsBySubject(String subject) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _questions = await _questionService.getQuestionsBySubject(subject);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createQuestion({
    required String title,
    required String description,
    required String questionText,
    required String correctAnswer,
    required List<String> options,
    required String questionType,
    required String difficulty,
    required int pointsValue,
    required String createdBy,
    required String subject,
  }) async {
    try {
      final question = QuestionModel(
        id: '',
        title: title,
        description: description,
        questionText: questionText,
        correctAnswer: correctAnswer,
        options: options,
        questionType: questionType,
        difficulty: difficulty,
        pointsValue: pointsValue,
        createdBy: createdBy,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        subject: subject,
        isActive: true,
      );

      final success = await _questionService.createQuestion(question);
      if (success) {
        await loadQuestions();
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> updateQuestion(QuestionModel question) async {
    try {
      final success = await _questionService.updateQuestion(question);
      if (success) {
        await loadQuestions();
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> deleteQuestion(String questionId) async {
    try {
      final success = await _questionService.deleteQuestion(questionId);
      if (success) {
        await loadQuestions();
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> toggleQuestionStatus(String questionId, bool isActive) async {
    try {
      final success = await _questionService.toggleQuestionStatus(questionId, isActive);
      if (success) {
        await loadQuestions();
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<QuestionModel?> getQuestionById(String questionId) async {
    try {
      return await _questionService.getQuestion(questionId);
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
