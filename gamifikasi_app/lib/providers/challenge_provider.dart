import 'package:flutter/material.dart';
import '../models/challenge_model.dart';
import '../services/challenge_service.dart';

class ChallengeProvider with ChangeNotifier {
  final ChallengeService _challengeService = ChallengeService();

  List<ChallengeModel> _challenges = [];
  ChallengeModel? _selectedChallenge;
  bool _isLoading = false;
  String? _errorMessage;

  List<ChallengeModel> get challenges => _challenges;
  ChallengeModel? get selectedChallenge => _selectedChallenge;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> createChallenge(ChallengeModel challenge) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _challengeService.createChallenge(challenge);
      if (success) {
        await loadChallenges();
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

  Future<bool> updateChallenge(ChallengeModel challenge) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _challengeService.updateChallenge(challenge);
      if (success) {
        await loadChallenges();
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

  Future<bool> deleteChallenge(String challengeId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _challengeService.deleteChallenge(challengeId);
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadChallenges({String? difficulty, String? language}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _challenges = await _challengeService.getChallenges(
        difficulty: difficulty,
        language: language,
      );
    } catch (e) {
      _errorMessage = null;
      _challenges = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectChallenge(String challengeId) async {
    try {
      _selectedChallenge =
          await _challengeService.getChallenge(challengeId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void listenToChallenges() {
    _challengeService.getChallengesStream().listen((challenges) {
      _challenges = challenges;
      notifyListeners();
    });
  }
}
