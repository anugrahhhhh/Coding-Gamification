import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../services/auth_service.dart';
import '../../utils/colors.dart';
import '../../widgets/loading_widget.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({Key? key}) : super(key: key);

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  int _selectedGroupSize = 3;
  List<UserModel> _allStudents = [];
  Set<String> _selectedMembers = {};
  bool _isLoading = false;
  bool _isLoadingStudents = false;

  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    setState(() {
      _isLoadingStudents = true;
    });

    final students = await _authService.getAllStudents();
    final currentUserId = context.read<AuthProvider>().currentUser?.uid;

    setState(() {
      _allStudents = students
          .where((student) => student.uid != currentUserId)
          .toList();
      _isLoadingStudents = false;
      _selectedMembers.add(currentUserId ?? '');
    });
  }

  void _toggleMemberSelection(String userId) {
    setState(() {
      if (_selectedMembers.contains(userId)) {
        _selectedMembers.remove(userId);
      } else {
        if (_selectedMembers.length < _selectedGroupSize) {
          _selectedMembers.add(userId);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Maksimal $_selectedGroupSize anggota'),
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

    if (_selectedMembers.length < _selectedGroupSize) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pilih $_selectedGroupSize anggota'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authProvider = context.read<AuthProvider>();
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User tidak ditemukan'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
      return;
    }

    final success = await context.read<GroupProvider>().createGroup(
      name: _nameController.text,
      description: _descriptionController.text,
      leaderId: currentUser.uid,
      memberIds: const [],
      maxMembers: _selectedGroupSize,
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Kelompok'),
        backgroundColor: AppColors.surface,
      ),
      body: _isLoadingStudents
          ? const LoadingWidget()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Nama Kelompok',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _descriptionController,
                    decoration: InputDecoration(
                      labelText: 'Deskripsi Kelompok',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Jumlah Anggota',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: DropdownButton<int>(
                      value: _selectedGroupSize,
                      isExpanded: true,
                      underline: const SizedBox(),
                      items: [3, 4, 5].map((size) {
                        return DropdownMenuItem(
                          value: size,
                          child: Text('$size Orang'),
                        );
                      }).toList(),
                      onChanged: _selectedMembers.length == 1
                          ? (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedGroupSize = value;
                                });
                              }
                            }
                          : null,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Pilih Anggota Kelompok',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.4,
                    ),
                    child: _allStudents.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Text('Tidak ada siswa lain'),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _allStudents.length,
                            itemBuilder: (context, index) {
                              final student = _allStudents[index];
                              final isSelected = _selectedMembers.contains(student.uid);
                              final isDisabled = !isSelected &&
                                  _selectedMembers.length >= _selectedGroupSize;

                              return CheckboxListTile(
                                title: Text(student.fullName),
                                subtitle: Text(student.email),
                                value: isSelected,
                                enabled: !isDisabled,
                                onChanged: isDisabled
                                    ? null
                                    : (_) => _toggleMemberSelection(student.uid),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Anggota terpilih: ${_selectedMembers.length}/$_selectedGroupSize',
                    style: TextStyle(
                      fontSize: 14,
                      color: _selectedMembers.length == _selectedGroupSize
                          ? AppColors.success
                          : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _createGroup,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: Colors.grey.shade300,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Buat Kelompok',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
