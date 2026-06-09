import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/group_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/competition_provider.dart';
import '../../providers/group_provider.dart';
import '../../utils/colors.dart';

class CompetitionRegisterScreen extends StatefulWidget {
  final String competitionId;
  final String competitionType;

  const CompetitionRegisterScreen({
    super.key,
    required this.competitionId,
    required this.competitionType,
  });

  @override
  State<CompetitionRegisterScreen> createState() =>
      _CompetitionRegisterScreenState();
}

class _CompetitionRegisterScreenState extends State<CompetitionRegisterScreen> {
  late String _registrationType;
  GroupModel? _selectedGroup;
  bool _isLoading = false;
  List<GroupModel> _userGroups = [];

  @override
  void initState() {
    super.initState();
    if (widget.competitionType == 'group') {
      _registrationType = 'group';
    } else if (widget.competitionType == 'mixed') {
      _registrationType = 'individual';
    } else {
      _registrationType = 'individual';
    }
    _loadUserGroups();
  }

  Future<void> _loadUserGroups() async {
    final user = context.read<AuthProvider>().currentUser;
    final competition = context.read<CompetitionProvider>().selectedCompetition;
    final hasGroupQuota = competition != null && competition.groupQuota > 0;

    if (user != null &&
        (widget.competitionType == 'group' ||
            widget.competitionType == 'mixed' ||
            hasGroupQuota)) {
      await context.read<GroupProvider>().getAllGroups();
      if (mounted) {
        setState(() {
          final allGroups = context.read<GroupProvider>().allGroups;
          _userGroups = allGroups
              .where((group) => group.memberIds.contains(user.uid))
              .toList();
        });
      }
    }
  }

  Future<void> _register() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    setState(() {
      _isLoading = true;
    });

    late bool success;

    if (_registrationType == 'individual') {
      success = await context
          .read<CompetitionProvider>()
          .registerUserForCompetition(
            competitionId: widget.competitionId,
            userId: user.uid,
          );
    } else if (_registrationType == 'group') {
      if (_selectedGroup == null) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih kelompok terlebih dahulu'),
            backgroundColor: AppColors.danger,
          ),
        );
        return;
      }
      success = await context
          .read<CompetitionProvider>()
          .registerGroupForCompetition(
            competitionId: widget.competitionId,
            groupId: _selectedGroup!.id,
          );
    } else {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih jenis pendaftaran terlebih dahulu'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Berhasil mendaftar kompetisi'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
        Navigator.pop(context);
      } else {
        final errorMessage =
            context.read<CompetitionProvider>().errorMessage;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              errorMessage ?? 'Gagal mendaftar kompetisi',
            ),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final competition = context.read<CompetitionProvider>().selectedCompetition;
    final hasGroupQuota = competition != null && competition.groupQuota > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pendaftaran Kompetisi'),
        backgroundColor: AppColors.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pilih Tipe Pendaftaran',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    if (widget.competitionType != 'group') ...[
                      _buildRegistrationOption(
                        title: 'Pendaftaran Individu',
                        subtitle: 'Ikuti kompetisi sebagai individu',
                        value: 'individual',
                        isSelected: _registrationType == 'individual',
                        onTap: () {
                          setState(() {
                            _registrationType = 'individual';
                            _selectedGroup = null;
                          });
                        },
                      ),
                    ],
                    if (widget.competitionType == 'group' ||
                        widget.competitionType == 'mixed') ...[
                      const SizedBox(height: 12),
                      _buildRegistrationOption(
                        title: 'Pendaftaran Kelompok',
                        subtitle: 'Ikuti kompetisi bersama kelompok',
                        value: 'group',
                        isSelected: _registrationType == 'group',
                        onTap: () {
                          setState(() {
                            _registrationType = 'group';
                          });
                        },
                      ),
                    ],
                    if (hasGroupQuota &&
                        widget.competitionType == 'individual') ...[
                      const SizedBox(height: 12),
                      _buildRegistrationOption(
                        title: 'Pendaftaran Kelompok',
                        subtitle: 'Ikuti kompetisi bersama kelompok',
                        value: 'group',
                        isSelected: _registrationType == 'group',
                        onTap: () {
                          setState(() {
                            _registrationType = 'group';
                          });
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (_registrationType == 'group' &&
                (widget.competitionType == 'group' ||
                    widget.competitionType == 'mixed' ||
                    hasGroupQuota))
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  Text(
                    'Pilih Kelompok',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  if (_userGroups.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Anda belum memiliki kelompok',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _userGroups.length,
                      itemBuilder: (context, index) {
                        final group = _userGroups[index];
                        final isSelected = _selectedGroup?.id == group.id;

                        return Card(
                          color: isSelected
                              ? AppColors.primaryLight
                              : Colors.white,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _selectedGroup = isSelected ? null : group;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          group.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${group.memberIds.length}/${group.maxMembers} Anggota',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle,
                                      color: AppColors.primary,
                                    )
                                  else
                                    Icon(
                                      Icons.circle_outlined,
                                      color: Colors.grey.shade400,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : (_registrationType == 'group' &&
                            (widget.competitionType == 'group' ||
                                widget.competitionType == 'mixed' ||
                                hasGroupQuota) &&
                            _selectedGroup == null)
                        ? null
                        : _register,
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
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Daftar Sekarang',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegistrationOption({
    required String title,
    required String subtitle,
    required String value,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? AppColors.primaryLight : Colors.white,
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.grey.shade400,
                  width: 2,
                ),
                color: isSelected ? AppColors.primary : Colors.white,
              ),
              child: isSelected
                  ? const Center(
                      child: Icon(
                        Icons.check,
                        size: 14,
                        color: Colors.white,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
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
