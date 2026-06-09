import 'package:flutter/material.dart';
import '../models/competition_model.dart';
import '../services/competition_service.dart';

class CompetitionProvider with ChangeNotifier {
  final CompetitionService _competitionService = CompetitionService();

  List<CompetitionModel> _competitions = [];
  List<CompetitionModel> _userCompetitions = [];
  CompetitionModel? _selectedCompetition;
  bool _isLoading = false;
  String? _errorMessage;

  List<CompetitionModel> get competitions => _competitions;
  List<CompetitionModel> get userCompetitions => _userCompetitions;
  CompetitionModel? get selectedCompetition => _selectedCompetition;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> createCompetition(CompetitionModel competition) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _competitionService.createCompetition(competition);
      if (success) {
        await loadCompetitions();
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

  Future<bool> registerUserForCompetition({
    required String competitionId,
    required String userId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final hasQuota = await _competitionService.hasQuotaAvailable(competitionId);
      if (!hasQuota) {
        _errorMessage = 'Kuota kompetisi sudah penuh';
        return false;
      }

      final success = await _competitionService.registerUserForCompetition(
        competitionId: competitionId,
        userId: userId,
      );

      if (success) {
        await selectCompetition(competitionId);
        await loadUserCompetitions(userId);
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

  Future<bool> registerGroupForCompetition({
    required String competitionId,
    required String groupId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final hasQuota = await _competitionService.hasQuotaAvailable(competitionId);
      if (!hasQuota) {
        _errorMessage = 'Kuota kompetisi sudah penuh';
        return false;
      }

      return await _competitionService.registerGroupForCompetition(
        competitionId: competitionId,
        groupId: groupId,
      );
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> unregisterUserFromCompetition({
    required String competitionId,
    required String userId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _competitionService.unregisterUserFromCompetition(
        competitionId: competitionId,
        userId: userId,
      );
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateCompetition(CompetitionModel competition) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _competitionService.updateCompetition(competition);
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCompetition(String competitionId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _competitionService.deleteCompetition(competitionId);
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCompetitions({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _competitions =
          await _competitionService.getCompetitions(status: status);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserCompetitions(String userId) async {
    try {
      _userCompetitions = await _competitionService.getUserCompetitions(userId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  Future<void> selectCompetition(String competitionId) async {
    try {
      _selectedCompetition =
          await _competitionService.getCompetition(competitionId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  Future<bool> checkQuotaAvailability(String competitionId) async {
    try {
      return await _competitionService.hasQuotaAvailable(competitionId);
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> submitResponse(CompetitionResponse response) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _competitionService.submitCompetitionResponse(response);
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void listenToCompetitions() {
    _competitionService.getCompetitionsStream().listen((competitions) {
      _competitions = competitions;
      notifyListeners();
    });
  }
}
