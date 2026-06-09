import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/challenge_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/submission_provider.dart';
import '../../providers/leaderboard_provider.dart';
import '../../providers/group_provider.dart';
import '../../services/ai_analysis_service.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class SubmissionScreen extends StatefulWidget {
  final ChallengeModel challenge;

  const SubmissionScreen({
    super.key,
    required this.challenge,
  });

  @override
  State<SubmissionScreen> createState() => _SubmissionScreenState();
}

class _SubmissionScreenState extends State<SubmissionScreen> {
  late TextEditingController _answerController;
  bool _isSubmitting = false;
  final AIAnalysisService _aiService = AIAnalysisService();

  @override
  void initState() {
    super.initState();
    _answerController = TextEditingController();
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _submitAnswer() async {
    if (_answerController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan masukkan jawaban')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final aiScore = await _aiService.analyzeAnswer(
        userAnswer: _answerController.text,
        expectedAnswer: widget.challenge.expectedAnswer,
      );

      final pointsEarned = _aiService.calculatePoints(
        aiScore: aiScore,
        maxPoints: widget.challenge.pointsValue,
      );

      final feedback = _aiService.generateFeedback(aiScore);

      if (mounted) {
        _showResultDialog(aiScore, pointsEarned, feedback);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showResultDialog(double aiScore, int points, String feedback) {
    final percentage = (aiScore * 100).toStringAsFixed(0);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hasil Analisis'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _getScoreColor(aiScore).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _getScoreColor(aiScore)),
                ),
                child: Column(
                  children: [
                    Text(
                      '$percentage%',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: _getScoreColor(aiScore),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$points / ${widget.challenge.pointsValue} Poin',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: _getScoreColor(aiScore),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Feedback:',
                      style: AppTextStyles.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      feedback,
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildScoreBreakdown(aiScore),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ulang Coba'),
          ),
          ElevatedButton(
            onPressed: () => _confirmSubmission(points),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreBreakdown(double aiScore) {
    final percentage = (aiScore * 100).toInt();
    final scoreCategory = aiScore >= 0.95
        ? 'Sempurna'
        : aiScore >= 0.80
            ? 'Baik'
            : aiScore >= 0.70
                ? 'Cukup Baik'
                : aiScore >= 0.50
                    ? 'Cukup'
                    : aiScore >= 0.10
                        ? 'Kurang'
                        : 'Kurang Memuaskan';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detail Analisis AI:',
            style: AppTextStyles.labelLarge,
          ),
          const SizedBox(height: 8),
          _buildScoreItem('Akurasi Jawaban', '$percentage%'),
          const SizedBox(height: 8),
          _buildScoreItem('Level Keberhasilan', scoreCategory),
          const SizedBox(height: 8),
          _buildScoreItem(
            'Kategori Poin',
            percentage > 80
                ? 'Poin Penuh'
                : percentage >= 10
                    ? 'Poin Sebagian'
                    : 'Tidak Ada Poin',
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Sistem Scoring: >80% = Poin Penuh | 10-80% = Poin Sebagian | <10% = 0 Poin',
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 11,
                color: Colors.blue,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreItem(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySmall),
        Text(value, style: AppTextStyles.labelMedium),
      ],
    );
  }

  Future<void> _confirmSubmission(int points) async {
    Navigator.pop(context);
    
    final authProvider = context.read<AuthProvider>();
    final groupProvider = context.read<GroupProvider>();
    
    if (authProvider.currentUser == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User tidak ditemukan')),
        );
      }
      return;
    }

    await _showSubmissionTypeDialog(points, authProvider.currentUser!.uid, groupProvider);
  }

  Future<void> _showSubmissionTypeDialog(int points, String userId, GroupProvider groupProvider) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Pilih Tipe Pengumpulan'),
        content: const Text('Apakah Anda ingin mengumpulkan jawaban sebagai individu atau kelompok?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _performSubmission(points, userId, null, false);
            },
            child: const Text('Individu'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showGroupSelectionDialog(points, userId, groupProvider);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('Kelompok', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _showGroupSelectionDialog(int points, String userId, GroupProvider groupProvider) async {
    await groupProvider.loadUserGroups(userId);
    
    final userGroups = groupProvider.userGroups;
    
    if (userGroups.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anda belum bergabung dengan kelompok')),
        );
      }
      return;
    }

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Pilih Kelompok'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: userGroups
                  .map((group) => ListTile(
                    title: Text(group.name),
                    subtitle: Text('${group.memberIds.length} anggota'),
                    onTap: () {
                      Navigator.pop(context);
                      _performSubmission(points, userId, group.id, true);
                    },
                  ))
                  .toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _performSubmission(int points, String userId, String? groupId, bool isGroupSubmission) async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      final submissionProvider = context.read<SubmissionProvider>();

      final success = await submissionProvider.submitAnswer(
        challengeId: widget.challenge.id,
        userId: userId,
        answer: _answerController.text,
        expectedAnswer: widget.challenge.expectedAnswer,
        maxPoints: widget.challenge.pointsValue,
        groupId: groupId,
        isGroupSubmission: isGroupSubmission,
      );

      if (mounted) {
        if (success) {
          final authProvider = context.read<AuthProvider>();
          await authProvider.refreshUserData();

          if (mounted) {
            context.read<LeaderboardProvider>().loadChallengeLeaderboard();
          }

          if (mounted) {
            final submissionType = isGroupSubmission ? 'Kelompok' : 'Individu';
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Jawaban $submissionType diterima! +$points Poin'),
                backgroundColor: AppColors.success,
              ),
            );
            _answerController.clear();
            Future.delayed(const Duration(seconds: 1), () {
              if (mounted) {
                Navigator.pop(context);
              }
            });
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Gagal menyimpan jawaban'),
                backgroundColor: AppColors.danger,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Color _getScoreColor(double score) {
    if (score >= 0.95) return AppColors.success;
    if (score >= 0.80) return const Color(0xFF10B981);
    if (score >= 0.60) return AppColors.warning;
    if (score >= 0.40) return const Color(0xFFF97316);
    return AppColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kirim Jawaban'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.challenge.title,
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: 8),
            Text(
              'Deskripsi: ${widget.challenge.description}',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Soal:',
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.divider),
              ),
              child: Text(
                widget.challenge.content,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  fontFamily: 'monospace',
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Jawaban Anda:',
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _answerController,
              maxLines: 8,
              enabled: !_isSubmitting,
              decoration: InputDecoration(
                hintText: 'Masukkan jawaban Anda di sini',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitAnswer,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Icon(Icons.check_circle),
                label: Text(_isSubmitting ? 'Menganalisis...' : 'Periksa Jawaban'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
