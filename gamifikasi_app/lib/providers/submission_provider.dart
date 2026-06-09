import 'package:flutter/material.dart';
import '../models/submission_model.dart';
import '../services/submission_service.dart';

class SubmissionProvider with ChangeNotifier {
  final SubmissionService _submissionService = SubmissionService();

  List<SubmissionModel> _userSubmissions = [];
  List<SubmissionModel> _challengeSubmissions = [];
  bool _isLoading = false;
  String? _errorMessage;
  double _userAverageScore = 0.0;

  List<SubmissionModel> get userSubmissions => _userSubmissions;
  List<SubmissionModel> get challengeSubmissions => _challengeSubmissions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get userAverageScore => _userAverageScore;

  Future<bool> submitChallenge({
    required String userId,
    required String challengeId,
    required String answer,
    required String expectedAnswer,
    int maxPoints = 10,
    String? groupId,
    bool isGroupSubmission = false,
  }) async {
    return submitAnswer(
      userId: userId,
      challengeId: challengeId,
      answer: answer,
      expectedAnswer: expectedAnswer,
      maxPoints: maxPoints,
      groupId: groupId,
      isGroupSubmission: isGroupSubmission,
    );
  }

  Future<bool> submitAnswer({
    required String userId,
    required String challengeId,
    required String answer,
    required String expectedAnswer,
    required int maxPoints,
    String? groupId,
    bool isGroupSubmission = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _submissionService.submitAnswer(
        userId: userId,
        challengeId: challengeId,
        answer: answer,
        expectedAnswer: expectedAnswer,
        maxPoints: maxPoints,
        groupId: groupId,
        isGroupSubmission: isGroupSubmission,
      );

      if (success) {
        await loadUserSubmissions(userId);
        await loadChallengeSubmissions(challengeId);
        _userAverageScore = await _submissionService.getUserAverageScore(userId);
      }

      return success;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserSubmissions(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _userSubmissions = await _submissionService.getUserSubmissions(userId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadChallengeSubmissions(String challengeId) async {
    try {
      _challengeSubmissions =
          await _submissionService.getChallengeSubmissions(challengeId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  Future<void> calculateUserAverageScore(String userId) async {
    try {
      _userAverageScore = await _submissionService.getUserAverageScore(userId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void listenToUserSubmissions(String userId) {
    _submissionService.getUserSubmissionsStream(userId).listen((submissions) {
      _userSubmissions = submissions;
      notifyListeners();
    });
  }
}
