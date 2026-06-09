import 'package:uuid/uuid.dart';
import 'package:logger/logger.dart';
import '../models/group_model.dart';
import '../config/constants.dart';
import 'firebase_service.dart';

class GroupService {
  final FirebaseService _firebaseService = FirebaseService();
  final Logger _logger = Logger();

  Future<GroupModel?> createGroup({
    required String name,
    required String description,
    required String leaderId,
    required List<String> memberIds,
    required int maxMembers,
  }) async {
    try {
      final allMembers = {...memberIds, leaderId}.toList();
      
      final group = GroupModel(
        id: const Uuid().v4(),
        name: name,
        description: description,
        leaderId: leaderId,
        memberIds: allMembers,
        maxMembers: maxMembers,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        totalPoints: 0,
        rank: 0,
        isActive: true,
      );

      await _firebaseService.setDocument(
        FirebaseCollections.groups,
        group.id,
        group.toJson(),
      );

      _logger.i('Group created: ${group.id}');
      return group;
    } catch (e) {
      _logger.e('Error creating group: $e');
      return null;
    }
  }

  Future<bool> addMemberToGroup(String groupId, String userId) async {
    try {
      final group = await getGroup(groupId);
      if (group == null) {
        _logger.e('Group not found: $groupId');
        return false;
      }

      if (group.memberIds.length >= group.maxMembers) {
        _logger.e('Group is full: $groupId');
        return false;
      }

      await _firebaseService.addToArray(
        FirebaseCollections.groups,
        groupId,
        'memberIds',
        userId,
      );

      _logger.i('Member added to group: $groupId - $userId');
      return true;
    } catch (e) {
      _logger.e('Error adding member to group: $e');
      return false;
    }
  }

  Future<bool> removeMemberFromGroup(String groupId, String userId) async {
    try {
      await _firebaseService.removeFromArray(
        FirebaseCollections.groups,
        groupId,
        'memberIds',
        userId,
      );

      _logger.i('Member removed from group: $groupId - $userId');
      return true;
    } catch (e) {
      _logger.e('Error removing member from group: $e');
      return false;
    }
  }

  Future<GroupModel?> getGroup(String groupId) async {
    try {
      final data = await _firebaseService.getDocument(
        FirebaseCollections.groups,
        groupId,
      );

      if (data != null) {
        return GroupModel.fromJson(data);
      }
      return null;
    } catch (e) {
      _logger.e('Error getting group: $e');
      return null;
    }
  }

  Future<List<GroupModel>> getUserGroups(String userId) async {
    try {
      final docs = await _firebaseService.getDocuments(
        FirebaseCollections.groups,
      );

      return docs
          .where((doc) {
            final group = GroupModel.fromJson(doc);
            return group.memberIds.contains(userId);
          })
          .map((doc) => GroupModel.fromJson(doc))
          .toList();
    } catch (e) {
      _logger.e('Error getting user groups: $e');
      return [];
    }
  }

  Future<List<GroupModel>> getLeaderGroups(String leaderId) async {
    try {
      final docs = await _firebaseService.queryDocuments(
        FirebaseCollections.groups,
        'leaderId',
        leaderId,
      );

      return docs.map((doc) => GroupModel.fromJson(doc)).toList();
    } catch (e) {
      _logger.e('Error getting leader groups: $e');
      return [];
    }
  }

  Future<bool> updateGroup(GroupModel group) async {
    try {
      final updatedGroup = group.copyWith(
        updatedAt: DateTime.now(),
      );

      await _firebaseService.updateDocument(
        FirebaseCollections.groups,
        group.id,
        updatedGroup.toJson(),
      );

      _logger.i('Group updated: ${group.id}');
      return true;
    } catch (e) {
      _logger.e('Error updating group: $e');
      return false;
    }
  }

  Future<bool> deleteGroup(String groupId) async {
    try {
      await _firebaseService.deleteDocument(
        FirebaseCollections.groups,
        groupId,
      );

      _logger.i('Group deleted: $groupId');
      return true;
    } catch (e) {
      _logger.e('Error deleting group: $e');
      return false;
    }
  }

  Future<bool> updateGroupPoints(String groupId, int points) async {
    try {
      await _firebaseService.incrementField(
        FirebaseCollections.groups,
        groupId,
        'totalPoints',
        points,
      );

      _logger.i('Group points updated: $groupId');
      return true;
    } catch (e) {
      _logger.e('Error updating group points: $e');
      return false;
    }
  }

  Future<bool> isMemberInGroup(String groupId, String userId) async {
    try {
      final group = await getGroup(groupId);
      return group?.memberIds.contains(userId) ?? false;
    } catch (e) {
      _logger.e('Error checking group membership: $e');
      return false;
    }
  }

  Stream<List<GroupModel>> getUserGroupsStream(String userId) {
    final stream = _firebaseService.getDocumentsStream(
      FirebaseCollections.groups,
      orderBy: 'createdAt',
      descending: true,
    );

    return stream.map((snapshot) {
      return snapshot.docs
          .where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final group = GroupModel.fromJson(data);
            return group.memberIds.contains(userId);
          })
          .map((doc) => GroupModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  Future<List<GroupModel>> getAllGroups() async {
    try {
      final docs = await _firebaseService.getDocuments(
        FirebaseCollections.groups,
      );

      return docs.map((doc) => GroupModel.fromJson(doc)).toList();
    } catch (e) {
      _logger.e('Error getting all groups: $e');
      return [];
    }
  }
}
