import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../services/auth_service.dart';
import '../../utils/colors.dart';
import '../../widgets/loading_widget.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;

  const GroupDetailScreen({
    Key? key,
    required this.groupId,
  }) : super(key: key);

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  late GroupProvider _groupProvider;
  final AuthService _authService = AuthService();
  List<UserModel> _memberDetails = [];
  bool _isLoadingMembers = false;

  @override
  void initState() {
    super.initState();
    _groupProvider = context.read<GroupProvider>();
    _loadGroupAndMembers();
  }

  Future<void> _loadGroupAndMembers() async {
    await _groupProvider.selectGroup(widget.groupId);
    final group = _groupProvider.selectedGroup;

    if (group != null) {
      setState(() {
        _isLoadingMembers = true;
      });

      final allUsers = await _authService.getAllStudents();
      final currentUser = context.read<AuthProvider>().currentUser;

      setState(() {
        _memberDetails = allUsers
            .where((user) => group.memberIds.contains(user.uid))
            .toList();
        _isLoadingMembers = false;
      });
    }
  }

  Future<void> _removeMember(String memberId) async {
    if (_groupProvider.selectedGroup?.leaderId != context.read<AuthProvider>().currentUser?.uid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hanya pemimpin grup yang dapat menghapus anggota'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    if (memberId == _groupProvider.selectedGroup?.leaderId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat menghapus pemimpin grup'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final success = await _groupProvider.removeMemberFromGroup(
      widget.groupId,
      memberId,
    );

    if (mounted) {
      if (success) {
        await _loadGroupAndMembers();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Anggota berhasil dihapus'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menghapus anggota'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  Future<void> _deleteGroup() async {
    if (_groupProvider.selectedGroup?.leaderId != context.read<AuthProvider>().currentUser?.uid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hanya pemimpin grup yang dapat menghapus grup'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kelompok'),
        content: const Text('Apakah Anda yakin ingin menghapus grup ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _groupProvider.deleteGroup(widget.groupId);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Kelompok berhasil dihapus'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Gagal menghapus kelompok'),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (mounted) {
          context.read<GroupProvider>().loadUserGroups(
                context.read<AuthProvider>().currentUser?.uid ?? '',
              );
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detail Kelompok'),
          backgroundColor: AppColors.surface,
        ),
        body: Consumer<GroupProvider>(
          builder: (context, groupProvider, _) {
            if (groupProvider.isLoading || _isLoadingMembers) {
              return const LoadingWidget();
            }

            final group = groupProvider.selectedGroup;
            if (group == null) {
              return const Center(
                child: Text('Kelompok tidak ditemukan'),
              );
            }

            final currentUser = context.read<AuthProvider>().currentUser;
            final isLeader = currentUser?.uid == group.leaderId;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            group.description,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Text(
                                            '${group.memberIds.length}/${group.maxMembers}',
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          const Text(
                                            'Anggota',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Text(
                                            '${group.totalPoints}',
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          const Text(
                                            'Poin',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Text(
                                            '${group.rank}',
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          const Text(
                                            'Peringkat',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Anggota Kelompok',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _memberDetails.length,
                    itemBuilder: (context, index) {
                      final member = _memberDetails[index];
                      final isLeadMember = member.uid == group.leaderId;

                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primary,
                            child: Text(
                              member.fullName[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(member.fullName),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(member.email),
                              if (isLeadMember)
                                const Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: Text(
                                    'Pemimpin Grup',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          trailing: isLeader && !isLeadMember
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.danger,
                                  ),
                                  onPressed: () => _removeMember(member.uid),
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  if (isLeader)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _deleteGroup,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.danger,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Hapus Kelompok',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
