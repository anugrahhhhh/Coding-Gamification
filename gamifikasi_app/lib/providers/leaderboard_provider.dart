import 'package:flutter/material.dart';
import '../models/leaderboard_model.dart';
import '../services/leaderboard_service.dart';

class LeaderboardProvider with ChangeNotifier {
  final LeaderboardService _leaderboardService = LeaderboardService();

  List<LeaderboardModel> _individualLeaderboard = [];
  List<LeaderboardModel> _groupLeaderboard = [];
  List<LeaderboardModel> _competitionLeaderboard = [];
  List<LeaderboardModel> _challengeLeaderboard = [];
  List<LeaderboardModel> _liveQuizLeaderboard = [];
  LeaderboardModel? _userEntry;
  LeaderboardModel? _groupEntry;
  bool _isLoading = false;
  String? _errorMessage;

  List<LeaderboardModel> get individualLeaderboard => _individualLeaderboard;
  List<LeaderboardModel> get groupLeaderboard => _groupLeaderboard;
  List<LeaderboardModel> get competitionLeaderboard => _competitionLeaderboard;
  List<LeaderboardModel> get challengeLeaderboard => _challengeLeaderboard;
  List<LeaderboardModel> get liveQuizLeaderboard => _liveQuizLeaderboard;
  LeaderboardModel? get userEntry => _userEntry;
  LeaderboardModel? get groupEntry => _groupEntry;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> updateUserLeaderboard({
    required String userId,
    required String userName,
    required String photoUrl,
    required int totalPoints,
    required int challengesCompleted,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _leaderboardService.updateUserLeaderboard(
        userId: userId,
        userName: userName,
        photoUrl: photoUrl,
        totalPoints: totalPoints,
        challengesCompleted: challengesCompleted,
      );
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateGroupLeaderboard({
    required String groupId,
    required String groupName,
    required int totalPoints,
    required int challengesCompleted,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _leaderboardService.updateGroupLeaderboard(
        groupId: groupId,
        groupName: groupName,
        totalPoints: totalPoints,
        challengesCompleted: challengesCompleted,
      );
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadIndividualLeaderboard({int? limit}) async {
    debugPrint('Loading individual leaderboard...');
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _individualLeaderboard =
          await _leaderboardService.getIndividualLeaderboard(limit: limit);
      debugPrint('Individual leaderboard loaded: ${_individualLeaderboard.length} entries');
      debugPrint('Entries: ${_individualLeaderboard.map((e) => '${e.entityName}(${e.totalPoints}pts)').join(", ")}');
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error loading individual leaderboard: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadGroupLeaderboard({int? limit}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _groupLeaderboard =
          await _leaderboardService.getGroupLeaderboard(limit: limit);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserLeaderboardEntry(String userId) async {
    try {
      _userEntry =
          await _leaderboardService.getUserLeaderboardEntry(userId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  Future<void> loadGroupLeaderboardEntry(String groupId) async {
    try {
      _groupEntry =
          await _leaderboardService.getGroupLeaderboardEntry(groupId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void listenToIndividualLeaderboard() {
    debugPrint('Setting up listener for individual leaderboard');
    _leaderboardService.getIndividualLeaderboardStream().listen((leaderboard) {
      debugPrint('Listener received ${leaderboard.length} leaderboard entries');
      _individualLeaderboard = leaderboard;
      notifyListeners();
    }, onError: (error) {
      debugPrint('Error in individual leaderboard listener: $error');
    });
  }

  void listenToGroupLeaderboard() {
    _leaderboardService.getGroupLeaderboardStream().listen((leaderboard) {
      _groupLeaderboard = leaderboard;
      notifyListeners();
    });
  }

  Future<void> loadCompetitionLeaderboard({int? limit}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _competitionLeaderboard =
          await _leaderboardService.getLeaderboardByType('competition', limit: limit);
      debugPrint('Competition leaderboard loaded: ${_competitionLeaderboard.length} entries');
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error loading competition leaderboard: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadChallengeLeaderboard({int? limit}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _challengeLeaderboard =
          await _leaderboardService.getLeaderboardByType('challenge', limit: limit);
      debugPrint('Challenge leaderboard loaded: ${_challengeLeaderboard.length} entries');
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error loading challenge leaderboard: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadLiveQuizLeaderboard({int? limit}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _liveQuizLeaderboard =
          await _leaderboardService.getLeaderboardByType('live_quiz', limit: limit);
      debugPrint('Live Quiz leaderboard loaded: ${_liveQuizLeaderboard.length} entries');
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error loading live quiz leaderboard: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void listenToCompetitionLeaderboard() {
    _leaderboardService.getLeaderboardByTypeStream('competition').listen((leaderboard) {
      _competitionLeaderboard = leaderboard;
      notifyListeners();
    }, onError: (error) {
      debugPrint('Error in competition leaderboard listener: $error');
    });
  }

  void listenToChallengeLeaderboard() {
    _leaderboardService.getLeaderboardByTypeStream('challenge').listen((leaderboard) {
      _challengeLeaderboard = leaderboard;
      notifyListeners();
    }, onError: (error) {
      debugPrint('Error in challenge leaderboard listener: $error');
    });
  }

  void listenToLiveQuizLeaderboard() {
    _leaderboardService.getLeaderboardByTypeStream('live_quiz').listen((leaderboard) {
      _liveQuizLeaderboard = leaderboard;
      notifyListeners();
    }, onError: (error) {
      debugPrint('Error in live quiz leaderboard listener: $error');
    });
  }
}
