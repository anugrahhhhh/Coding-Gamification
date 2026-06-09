import 'package:flutter/foundation.dart';
import '../models/live_quiz_model.dart';
import '../services/live_quiz_service.dart';

class LiveQuizProvider extends ChangeNotifier {
  final LiveQuizService _liveQuizService = LiveQuizService();

  List<LiveQuizModel> _liveQuizzes = [];
  List<LiveQuizModel> _activeLiveQuizzes = [];
  LiveQuizModel? _selectedQuiz;
  List<LiveQuizResponse> _quizResponses = [];
  bool _isLoading = false;
  String? _error;

  List<LiveQuizModel> get liveQuizzes => _liveQuizzes;
  List<LiveQuizModel> get activeLiveQuizzes => _activeLiveQuizzes;
  LiveQuizModel? get selectedQuiz => _selectedQuiz;
  List<LiveQuizResponse> get quizResponses => _quizResponses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadAllLiveQuizzes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _liveQuizzes = await _liveQuizService.getAllLiveQuizzes();
      _error = null;
    } catch (e) {
      _error = null;
      _liveQuizzes = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadActiveLiveQuizzes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _activeLiveQuizzes = await _liveQuizService.getActiveLiveQuizzes();
      _error = null;
    } catch (e) {
      _error = null;
      _activeLiveQuizzes = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectQuiz(String quizId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedQuiz = await _liveQuizService.getLiveQuiz(quizId);
      if (_selectedQuiz != null) {
        _quizResponses = await _liveQuizService.getQuizResponses(quizId);
      }
      _error = null;
    } catch (e) {
      _error = null;
      _quizResponses = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createLiveQuiz(LiveQuizModel quiz) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _liveQuizService.createLiveQuiz(quiz);
      if (success) {
        await loadAllLiveQuizzes();
        _error = null;
        return true;
      } else {
        _error = 'Gagal membuat quiz';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateLiveQuiz(LiveQuizModel quiz) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _liveQuizService.updateLiveQuiz(quiz);
      if (success) {
        if (_selectedQuiz?.id == quiz.id) {
          _selectedQuiz = quiz;
        }
        await loadAllLiveQuizzes();
        _error = null;
        return true;
      } else {
        _error = 'Gagal memperbarui quiz';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> publishLiveQuiz(String quizId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _liveQuizService.publishLiveQuiz(quizId);
      if (success) {
        await loadAllLiveQuizzes();
        _error = null;
        return true;
      } else {
        _error = 'Gagal mempublikasikan quiz';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> endLiveQuiz(String quizId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _liveQuizService.endLiveQuiz(quizId);
      if (success) {
        await loadAllLiveQuizzes();
        _error = null;
        return true;
      } else {
        _error = 'Gagal mengakhiri quiz';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitResponse(LiveQuizResponse response) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _liveQuizService.submitResponse(response);
      if (success) {
        if (_selectedQuiz?.id == response.quizId) {
          _quizResponses = await _liveQuizService.getQuizResponses(response.quizId);
        }
        _error = null;
        return true;
      } else {
        _error = 'Gagal mengirimkan jawaban';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteLiveQuiz(String quizId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _liveQuizService.deleteLiveQuiz(quizId);
      if (success) {
        await loadAllLiveQuizzes();
        _error = null;
        return true;
      } else {
        _error = 'Gagal menghapus quiz';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSelection() {
    _selectedQuiz = null;
    _quizResponses = [];
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
