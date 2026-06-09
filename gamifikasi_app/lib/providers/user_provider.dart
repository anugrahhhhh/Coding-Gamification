import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';
import '../config/constants.dart';

class UserProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;
  List<UserModel> _allUsers = [];

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<UserModel> get allUsers => _allUsers;

  Future<void> loadUser(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _firebaseService.getDocument(
        FirebaseCollections.users,
        userId,
      );

      if (data != null) {
        _user = UserModel.fromJson(data);
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUser(UserModel user) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _firebaseService.updateDocument(
        FirebaseCollections.users,
        user.uid,
        user.toJson(),
      );

      if (success) {
        _user = user;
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

  Future<bool> addGroupToUser(String userId, String groupId) async {
    try {
      return await _firebaseService.addToArray(
        FirebaseCollections.users,
        userId,
        'groupIds',
        groupId,
      );
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> removeGroupFromUser(String userId, String groupId) async {
    try {
      return await _firebaseService.removeFromArray(
        FirebaseCollections.users,
        userId,
        'groupIds',
        groupId,
      );
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> addCompetitionToUser(String userId, String competitionId) async {
    try {
      return await _firebaseService.addToArray(
        FirebaseCollections.users,
        userId,
        'competitionIds',
        competitionId,
      );
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> removeCompetitionFromUser(String userId, String competitionId) async {
    try {
      return await _firebaseService.removeFromArray(
        FirebaseCollections.users,
        userId,
        'competitionIds',
        competitionId,
      );
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> updateUserPoints(String userId, int pointsToAdd) async {
    try {
      return await _firebaseService.incrementField(
        FirebaseCollections.users,
        userId,
        'totalPoints',
        pointsToAdd,
      );
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    }
  }

  Future<void> getAllUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _firebaseService.getDocuments(
        FirebaseCollections.users,
      );

      _allUsers = data.map((doc) => UserModel.fromJson(doc)).toList();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
