import 'package:flutter/material.dart';
import '../models/group_model.dart';
import '../services/group_service.dart';

class GroupProvider with ChangeNotifier {
  final GroupService _groupService = GroupService();

  List<GroupModel> _userGroups = [];
  List<GroupModel> _allGroups = [];
  GroupModel? _selectedGroup;
  bool _isLoading = false;
  String? _errorMessage;

  List<GroupModel> get userGroups => _userGroups;
  List<GroupModel> get allGroups => _allGroups;
  GroupModel? get selectedGroup => _selectedGroup;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> createGroup({
    required String name,
    required String description,
    required String leaderId,
    required List<String> memberIds,
    required int maxMembers,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final group = await _groupService.createGroup(
        name: name,
        description: description,
        leaderId: leaderId,
        memberIds: memberIds,
        maxMembers: maxMembers,
      );

      if (group != null) {
        await getAllGroups();
        await loadUserGroups(leaderId);
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addMemberToGroup(String groupId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _groupService.addMemberToGroup(groupId, userId);
      if (success) {
        await selectGroup(groupId);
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

  Future<bool> removeMemberFromGroup(String groupId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _groupService.removeMemberFromGroup(groupId, userId);
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateGroup(GroupModel group) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _groupService.updateGroup(group);
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteGroup(String groupId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _groupService.deleteGroup(groupId);
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUserGroups(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _userGroups = await _groupService.getUserGroups(userId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectGroup(String groupId) async {
    try {
      _selectedGroup = await _groupService.getGroup(groupId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void listenToUserGroups(String userId) {
    _groupService.getUserGroupsStream(userId).listen((groups) {
      _userGroups = groups;
      notifyListeners();
    });
  }

  Future<void> getAllGroups() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allGroups = await _groupService.getAllGroups();
    } catch (e) {
      _errorMessage = e.toString();
      _allGroups = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
