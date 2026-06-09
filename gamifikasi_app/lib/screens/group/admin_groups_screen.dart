import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group_model.dart';
import '../../models/user_model.dart';
import '../../providers/group_provider.dart';
import '../../services/auth_service.dart';
import '../../utils/colors.dart';
import '../../widgets/loading_widget.dart';

class AdminGroupsScreen extends StatefulWidget {
  const AdminGroupsScreen({super.key});

  @override
  State<AdminGroupsScreen> createState() => _AdminGroupsScreenState();
}

class _AdminGroupsScreenState extends State<AdminGroupsScreen> {
  final AuthService _authService = AuthService();
  List<GroupModel> _allGroups = [];
  List<GroupModel> _filteredGroups = [];
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAllGroups();
    _searchController.addListener(_filterGroups);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterGroups() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredGroups = _allGroups;
      } else {
        _filteredGroups = _allGroups.where((group) {
          return group.name.toLowerCase().contains(query) ||
              group.description.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  Future<void> _loadAllGroups() async {
    setState(() {
      _isLoading = true;
    });

    await context.read<GroupProvider>().getAllGroups();
    if (mounted) {
      setState(() {
        _allGroups = context.read<GroupProvider>().allGroups;
        _filterGroups();
        _isLoading = false;
      });
    }
  }

  void _showCreateGroupDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _CreateGroupDialog(
        onUpdate: _loadAllGroups,
      ),
    );
  }

  Future<void> _deleteGroup(String groupId) async {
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
      final success = await context.read<GroupProvider>().deleteGroup(groupId);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Kelompok berhasil dihapus'),
              backgroundColor: AppColors.success,
            ),
          );
          await _loadAllGroups();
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kelompok'),
        backgroundColor: AppColors.surface,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateGroupDialog(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const LoadingWidget()
          : Column(
              children: [
                if (_allGroups.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari kelompok...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                Expanded(
                  child: _allGroups.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.group, size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 16),
                              const Text('Tidak ada kelompok'),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () => _showCreateGroupDialog(context),
                                icon: const Icon(Icons.add),
                                label: const Text('Buat Kelompok Baru'),
                              ),
                            ],
                          ),
                        )
                      : _filteredGroups.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
                                  const SizedBox(height: 16),
                                  const Text('Kelompok tidak ditemukan'),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      _searchController.clear();
                                    },
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Reset Pencarian'),
                                  ),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadAllGroups,
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _filteredGroups.length,
                                itemBuilder: (context, index) {
                                  final group = _filteredGroups[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ExpansionTile(
                          title: Text(
                            group.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${group.memberIds.length}/${group.maxMembers} Anggota • ${group.totalPoints} Poin',
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Deskripsi:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(group.description),
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.blue.withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.group,
                                            color: Colors.blue, size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Anggota: ${group.memberIds.length}/${group.maxMembers}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  FutureBuilder<List<UserModel>>(
                                    future: _authService.getAllStudents(),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const SizedBox(
                                          height: 40,
                                          child:
                                              CircularProgressIndicator(),
                                        );
                                      }

                                      if (!snapshot.hasData ||
                                          snapshot.data!.isEmpty) {
                                        return const Text(
                                            'Tidak dapat memuat anggota');
                                      }

                                      final allUsers = snapshot.data ?? [];
                                      final members = allUsers
                                          .where((user) =>
                                              group.memberIds
                                                  .contains(user.uid))
                                          .toList();

                                      if (members.isEmpty) {
                                        return const Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 16.0),
                                          child: Text(
                                            'Tidak ada anggota',
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 14,
                                            ),
                                          ),
                                        );
                                      }

                                      return Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.grey.shade300),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Column(
                                          children: [
                                            ...members.asMap().entries.map(
                                              (entry) {
                                                final index = entry.key;
                                                final member = entry.value;
                                                final isLeader = member.uid ==
                                                    group.leaderId;
                                                final isLast =
                                                    index == members.length - 1;

                                                return Column(
                                                  children: [
                                                    ListTile(
                                                      contentPadding:
                                                          const EdgeInsets
                                                              .symmetric(
                                                              horizontal: 12,
                                                              vertical: 8),
                                                      leading: CircleAvatar(
                                                        backgroundColor:
                                                            isLeader
                                                                ? AppColors
                                                                    .primary
                                                                : Colors.grey
                                                                    .shade300,
                                                        radius: 20,
                                                        child: Text(
                                                          member.fullName[0]
                                                              .toUpperCase(),
                                                          style: TextStyle(
                                                            color: isLeader
                                                                ? Colors.white
                                                                : Colors.grey
                                                                    .shade700,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                      ),
                                                      title: Text(
                                                        member.fullName,
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                      subtitle: Text(
                                                        member.email,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      trailing: isLeader
                                                          ? const Chip(
                                                              label: Text(
                                                                'Ketua',
                                                                style: TextStyle(
                                                                  fontSize: 11,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                              ),
                                                              backgroundColor:
                                                                  AppColors
                                                                      .primary,
                                                              labelStyle:
                                                                  const TextStyle(
                                                                    color: Colors
                                                                        .white,
                                                                  ),
                                                            )
                                                          : Icon(
                                                              Icons
                                                                  .person_outline,
                                                              color: Colors.grey
                                                                  .shade500,
                                                              size: 20,
                                                            ),
                                                    ),
                                                    if (!isLast)
                                                      Divider(
                                                        height: 1,
                                                        color: Colors.grey
                                                            .shade300,
                                                        indent: 12,
                                                        endIndent: 12,
                                                      ),
                                                  ],
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.person_add),
                                        label: const Text('Kelola Anggota'),
                                        onPressed: () {
                                          _showManageMembersDialog(
                                              context, group);
                                        },
                                      ),
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.edit),
                                        label: const Text('Edit'),
                                        onPressed: () {
                                          _showEditGroupDialog(
                                              context, group);
                                        },
                                      ),
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.delete),
                                        label: const Text('Hapus'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.danger,
                                        ),
                                        onPressed: () =>
                                            _deleteGroup(group.id),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                            ),
                            ),
              ],
            ),
    );
  }

  void _showManageMembersDialog(BuildContext context, GroupModel group) {
    showDialog(
      context: context,
      builder: (context) => _ManageMembersDialog(
        group: group,
        onUpdate: _loadAllGroups,
      ),
    );
  }

  void _showEditGroupDialog(BuildContext context, GroupModel group) {
    showDialog(
      context: context,
      builder: (context) => _EditGroupDialog(
        group: group,
        onUpdate: _loadAllGroups,
      ),
    );
  }
}

class _ManageMembersDialog extends StatefulWidget {
  final GroupModel group;
  final VoidCallback onUpdate;

  const _ManageMembersDialog({
    required this.group,
    required this.onUpdate,
  });

  @override
  State<_ManageMembersDialog> createState() => _ManageMembersDialogState();
}

class _ManageMembersDialogState extends State<_ManageMembersDialog> {
  final AuthService _authService = AuthService();
  List<UserModel> _allStudents = [];
  late Set<String> _selectedMembers;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedMembers = Set.from(widget.group.memberIds);
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final students = await _authService.getAllStudents();
    setState(() {
      _allStudents = students;
    });
  }

  void _toggleMemberSelection(String userId) {
    setState(() {
      if (_selectedMembers.contains(userId)) {
        if (userId != widget.group.leaderId) {
          _selectedMembers.remove(userId);
        }
      } else {
        if (_selectedMembers.length < widget.group.maxMembers) {
          _selectedMembers.add(userId);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('Maksimal ${widget.group.maxMembers} anggota'),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      }
    });
  }

  Future<void> _updateMembers() async {
    setState(() {
      _isLoading = true;
    });

    final updatedGroup = widget.group.copyWith(
      memberIds: _selectedMembers.toList(),
    );

    final success =
        await context.read<GroupProvider>().updateGroup(updatedGroup);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Anggota kelompok berhasil diperbarui'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
        widget.onUpdate();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memperbarui anggota kelompok'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentMembers = _allStudents
        .where((user) => _selectedMembers.contains(user.uid))
        .toList();
    final availableMembers = _allStudents
        .where((user) => !_selectedMembers.contains(user.uid))
        .toList();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width > 600
              ? 600
              : MediaQuery.of(context).size.width * 0.9,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Kelola Anggota Kelompok',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_selectedMembers.length}/${widget.group.maxMembers}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline,
                        color: Colors.green, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Anggota saat ini: ${currentMembers.length}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (currentMembers.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.group,
                            size: 40, color: Colors.grey.shade300),
                        const SizedBox(height: 8),
                        const Text(
                          'Tidak ada anggota',
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: currentMembers.length,
                    itemBuilder: (context, index) {
                      final member = currentMembers[index];
                      final isLeader = member.uid == widget.group.leaderId;
                      final isLast = index == currentMembers.length - 1;

                      return Column(
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            leading: CircleAvatar(
                              radius: 18,
                              backgroundColor: isLeader
                                  ? AppColors.primary
                                  : Colors.blue.shade100,
                              child: Text(
                                member.fullName[0].toUpperCase(),
                                style: TextStyle(
                                  color: isLeader
                                      ? Colors.white
                                      : AppColors.primary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              member.fullName,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              member.email,
                              style: const TextStyle(fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: isLeader
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.star,
                                            size: 14, color: Colors.white),
                                        SizedBox(width: 4),
                                        Text(
                                          'Ketua',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        color: AppColors.danger, size: 20),
                                    onPressed: () {
                                      setState(() {
                                        _selectedMembers.remove(member.uid);
                                      });
                                    },
                                    tooltip: 'Hapus anggota',
                                  ),
                          ),
                          if (!isLast)
                            Divider(
                              height: 1,
                              color: Colors.grey.shade300,
                              indent: 12,
                              endIndent: 12,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.orange.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.person_add,
                        color: Colors.orange, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tambah Anggota: ${availableMembers.length} tersedia',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (availableMembers.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.sentiment_satisfied_alt,
                            size: 40, color: Colors.grey.shade300),
                        const SizedBox(height: 8),
                        const Text(
                          'Semua anggota sudah ditambahkan\natau kuota penuh',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: availableMembers.length,
                    itemBuilder: (context, index) {
                      final student = availableMembers[index];
                      final isDisabled = _selectedMembers.length >=
                          widget.group.maxMembers;
                      final isLast = index == availableMembers.length - 1;

                      return Column(
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            enabled: !isDisabled,
                            leading: CircleAvatar(
                              radius: 18,
                              backgroundColor: isDisabled
                                  ? Colors.grey.shade300
                                  : Colors.green.shade100,
                              child: Text(
                                student.fullName[0].toUpperCase(),
                                style: TextStyle(
                                  color: isDisabled
                                      ? Colors.grey.shade600
                                      : Colors.green.shade700,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              student.fullName,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isDisabled
                                    ? Colors.grey.shade500
                                    : Colors.black,
                              ),
                            ),
                            subtitle: Text(
                              student.email,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDisabled
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: IconButton(
                              icon: Icon(Icons.add_circle_outline,
                                  color: isDisabled
                                      ? Colors.grey.shade300
                                      : Colors.green,
                                  size: 20),
                              onPressed: isDisabled
                                  ? null
                                  : () {
                                      _toggleMemberSelection(student.uid);
                                    },
                              tooltip: isDisabled ? 'Kuota penuh' : 'Tambah anggota',
                            ),
                          ),
                          if (!isLast)
                            Divider(
                              height: 1,
                              color: Colors.grey.shade300,
                              indent: 12,
                              endIndent: 12,
                            ),
                        ],
                      );
                    },
                  ),
                ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _updateMembers,
                    child: _isLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Simpan Perubahan'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditGroupDialog extends StatefulWidget {
  final GroupModel group;
  final VoidCallback onUpdate;

  const _EditGroupDialog({
    required this.group,
    required this.onUpdate,
  });

  @override
  State<_EditGroupDialog> createState() => _EditGroupDialogState();
}

class _EditGroupDialogState extends State<_EditGroupDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  final AuthService _authService = AuthService();
  List<UserModel> _allStudents = [];
  late Set<String> _selectedMembers;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.group.name);
    _descriptionController =
        TextEditingController(text: widget.group.description);
    _selectedMembers = Set.from(widget.group.memberIds);
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final students = await _authService.getAllStudents();
    setState(() {
      _allStudents = students;
    });
  }

  void _toggleMemberSelection(String userId) {
    setState(() {
      if (_selectedMembers.contains(userId)) {
        if (userId != widget.group.leaderId) {
          _selectedMembers.remove(userId);
        }
      } else {
        if (_selectedMembers.length < widget.group.maxMembers) {
          _selectedMembers.add(userId);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('Maksimal ${widget.group.maxMembers} anggota'),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      }
    });
  }

  Future<void> _updateGroup() async {
    setState(() {
      _isLoading = true;
    });

    final updatedGroup = widget.group.copyWith(
      name: _nameController.text,
      description: _descriptionController.text,
      memberIds: _selectedMembers.toList(),
    );

    final success =
        await context.read<GroupProvider>().updateGroup(updatedGroup);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kelompok berhasil diperbarui'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
        widget.onUpdate();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memperbarui kelompok'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width > 600
              ? 600
              : MediaQuery.of(context).size.width * 0.9,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Edit Kelompok',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Kelompok',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Pilih Anggota',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.3,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _allStudents.length,
                        itemBuilder: (context, index) {
                          final student = _allStudents[index];
                          final isSelected = _selectedMembers.contains(student.uid);
                          final isLeader = student.uid == widget.group.leaderId;
                          final isDisabled =
                              !isSelected && _selectedMembers.length >= widget.group.maxMembers;

                          return CheckboxListTile(
                            title: Text(student.fullName),
                            subtitle: Text(student.email),
                            value: isSelected,
                            enabled: !isDisabled || isSelected,
                            onChanged: (isLeader || isDisabled) && !isSelected
                                ? null
                                : (_) => _toggleMemberSelection(student.uid),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Anggota: ${_selectedMembers.length}/${widget.group.maxMembers}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _updateGroup,
                    child: _isLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Simpan Perubahan'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateGroupDialog extends StatefulWidget {
  final VoidCallback onUpdate;

  const _CreateGroupDialog({
    required this.onUpdate,
  });

  @override
  State<_CreateGroupDialog> createState() => _CreateGroupDialogState();
}

class _CreateGroupDialogState extends State<_CreateGroupDialog> {
  final AuthService _authService = AuthService();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _maxMembersController;
  List<UserModel> _allStudents = [];
  final Set<String> _selectedMembers = {};
  String? _selectedLeader;
  bool _isLoading = false;
  int _maxMembers = 3;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
    _maxMembersController = TextEditingController(text: '3');
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final students = await _authService.getAllStudents();
    setState(() {
      _allStudents = students;
    });
  }

  void _toggleMemberSelection(String userId) {
    setState(() {
      if (_selectedMembers.contains(userId)) {
        _selectedMembers.remove(userId);
      } else {
        if (_selectedMembers.length < _maxMembers) {
          _selectedMembers.add(userId);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Maksimal $_maxMembers anggota'),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      }
    });
  }

  Future<void> _createGroup() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama kelompok tidak boleh kosong'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    if (_selectedLeader == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih ketua kelompok'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final success = await context.read<GroupProvider>().createGroup(
      name: _nameController.text,
      description: _descriptionController.text,
      leaderId: _selectedLeader!,
      memberIds: _selectedMembers.toList(),
      maxMembers: _maxMembers,
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kelompok berhasil dibuat'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
        widget.onUpdate();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuat kelompok'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _maxMembersController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width > 600
              ? 600
              : MediaQuery.of(context).size.width * 0.9,
          maxHeight: MediaQuery.of(context).size.height * 0.95,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Buat Kelompok Baru',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Kelompok',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _maxMembersController,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Maksimal Anggota',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        setState(() {
                          _maxMembers = int.tryParse(value) ?? 3;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Pilih Ketua Kelompok *',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.2,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _allStudents.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: _allStudents.length,
                              itemBuilder: (context, index) {
                                final student = _allStudents[index];

                                return RadioListTile<String>(
                                  title: Text(student.fullName),
                                  subtitle: Text(student.email),
                                  value: student.uid,
                                  groupValue: _selectedLeader,
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedLeader = value;
                                    });
                                  },
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Pilih Anggota Tambahan',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.25,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _allStudents.length,
                        itemBuilder: (context, index) {
                          final student = _allStudents[index];
                          final isSelected = _selectedMembers.contains(student.uid);
                          final isLeader = student.uid == _selectedLeader;
                          final isDisabled =
                              !isSelected && _selectedMembers.length >= _maxMembers;

                          return CheckboxListTile(
                            title: Text(student.fullName),
                            subtitle: Text(student.email),
                            value: isSelected || isLeader,
                            enabled: !isDisabled || isSelected,
                            onChanged: isLeader
                                ? null
                                : (_) => _toggleMemberSelection(student.uid),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Anggota: ${_selectedMembers.length}/$_maxMembers (belum termasuk ketua)',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _createGroup,
                    child: _isLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Buat Kelompok'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
