import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/competition_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/competition_provider.dart';
import '../../utils/colors.dart';
import '../../utils/app_utils.dart';
import '../../widgets/loading_widget.dart';
import 'competition_register_screen.dart';
import 'competition_take_screen.dart';

class CompetitionDetailScreen extends StatefulWidget {
  final String competitionId;

  const CompetitionDetailScreen({
    Key? key,
    required this.competitionId,
  }) : super(key: key);

  @override
  State<CompetitionDetailScreen> createState() =>
      _CompetitionDetailScreenState();
}

class _CompetitionDetailScreenState extends State<CompetitionDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<CompetitionProvider>().selectCompetition(widget.competitionId);
    });
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'upcoming':
        return 'Mendatang';
      case 'ongoing':
        return 'Berlangsung';
      case 'completed':
        return 'Selesai';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'upcoming':
        return Colors.blue;
      case 'ongoing':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getCompetitionTimeStatus(CompetitionModel competition) {
    final now = DateTime.now();
    if (now.isBefore(competition.startDate)) {
      final duration = competition.startDate.difference(now);
      final days = duration.inDays;
      final hours = duration.inHours % 24;
      return 'Dimulai dalam $days hari $hours jam';
    } else if (now.isAfter(competition.endDate)) {
      return 'Kompetisi telah berakhir';
    } else {
      final duration = competition.endDate.difference(now);
      final days = duration.inDays;
      final hours = duration.inHours % 24;
      return 'Berlangsung, berakhir dalam $days hari $hours jam';
    }
  }

  bool _isCompetitionActive(CompetitionModel competition) {
    final now = DateTime.now();
    return now.isAfter(competition.startDate) && now.isBefore(competition.endDate);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CompetitionProvider>(
      builder: (context, competitionProvider, _) {
        final competition = competitionProvider.selectedCompetition;

        if (competitionProvider.isLoading || competition == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Kompetisi')),
            body: const LoadingWidget(),
          );
        }

        final user = context.read<AuthProvider>().currentUser;
        final isRegistered = competition.registeredUsers.contains(user?.uid);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Kompetisi'),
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
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    competition.title,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          _getStatusColor(competition.status)
                                              .withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      _getStatusLabel(competition.status),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: _getStatusColor(
                                          competition.status,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          competition.description,
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 16),
                        Divider(color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          'Tipe Kompetisi',
                          competition.competitionType == 'individual'
                              ? 'Individu'
                              : competition.competitionType == 'group'
                                  ? 'Kelompok'
                                  : 'Campuran',
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          'Tanggal Mulai',
                          AppUtils.formatDate(competition.startDate),
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow(
                          'Tanggal Berakhir',
                          AppUtils.formatDate(competition.endDate),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _isCompetitionActive(competition)
                                ? Colors.orange.withValues(alpha: 0.1)
                                : Colors.blue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _isCompetitionActive(competition)
                                  ? Colors.orange
                                  : Colors.blue,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _isCompetitionActive(competition)
                                    ? Icons.schedule
                                    : Icons.schedule_outlined,
                                color: _isCompetitionActive(competition)
                                    ? Colors.orange
                                    : Colors.blue,
                                size: 18,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _getCompetitionTimeStatus(competition),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: _isCompetitionActive(competition)
                                        ? Colors.orange.shade700
                                        : Colors.blue.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Kuota Peserta',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Flexible(
                                    child: Text(
                                      'Peserta Individu',
                                      style: TextStyle(fontSize: 13),
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      '${competition.individualRegisteredCount}/${competition.individualQuota}',
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: competition.individualQuota == 0
                                      ? 0
                                      : competition.individualRegisteredCount /
                                          competition.individualQuota,
                                  minHeight: 6,
                                  backgroundColor: Colors.grey.shade300,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    (competition.individualQuota == 0
                                                ? 0
                                                : competition.individualRegisteredCount /
                                                    competition.individualQuota) >=
                                            0.8
                                        ? AppColors.danger
                                        : AppColors.success,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Flexible(
                                    child: Text(
                                      'Peserta Kelompok',
                                      style: TextStyle(fontSize: 13),
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      '${competition.groupRegisteredCount}/${competition.groupQuota}',
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: competition.groupQuota == 0
                                      ? 0
                                      : competition.groupRegisteredCount /
                                          competition.groupQuota,
                                  minHeight: 6,
                                  backgroundColor: Colors.grey.shade300,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    (competition.groupQuota == 0
                                                ? 0
                                                : competition.groupRegisteredCount /
                                                    competition.groupQuota) >=
                                            0.8
                                        ? AppColors.danger
                                        : AppColors.success,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (!isRegistered)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (competition.registeredCount <
                                  competition.quota &&
                              _isCompetitionActive(competition))
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      CompetitionRegisterScreen(
                                    competitionId: widget.competitionId,
                                    competitionType:
                                        competition.competitionType,
                                  ),
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: Colors.grey.shade300,
                      ),
                      child: Text(
                        !_isCompetitionActive(competition)
                            ? 'Kompetisi Belum Dibuka'
                            : competition.registeredCount >=
                                    competition.quota
                                ? 'Kuota Penuh'
                                : 'Daftar Kompetisi',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_isCompetitionActive(competition))
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    CompetitionTakeScreen(
                                  competition: competition,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: Colors.green,
                          ),
                          child: const Text(
                            'Mulai Mengerjakan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        )
                      else
                        ElevatedButton(
                          onPressed: null,
                          style: ElevatedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                            disabledBackgroundColor: Colors.grey.shade300,
                          ),
                          child: Text(
                            DateTime.now().isAfter(competition.endDate)
                                ? 'Kompetisi Telah Berakhir'
                                : 'Kompetisi Belum Dimulai',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Batalkan Pendaftaran'),
                              content: const Text(
                                'Apakah Anda yakin ingin membatalkan pendaftaran?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Batal'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    _unregister(
                                      context,
                                      user!.uid,
                                    );
                                  },
                                  child: const Text(
                                    'Batalkan',
                                    style: TextStyle(
                                        color: AppColors.danger),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: AppColors.danger,
                        ),
                        child: const Text(
                          'Batalkan Pendaftaran',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _unregister(BuildContext context, String userId) async {
    final provider = context.read<CompetitionProvider>();
    final success = await provider.unregisterUserFromCompetition(
      competitionId: widget.competitionId,
      userId: userId,
    );

    if (mounted) {
      if (success) {
        provider.selectCompetition(widget.competitionId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pendaftaran dibatalkan'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membatalkan pendaftaran'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }
}
