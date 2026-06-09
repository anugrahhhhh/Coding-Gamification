import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/live_quiz_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../widgets/loading_widget.dart';
import 'live_quiz_take_screen.dart';

class LiveQuizAvailableScreen extends StatefulWidget {
  const LiveQuizAvailableScreen({Key? key}) : super(key: key);

  @override
  State<LiveQuizAvailableScreen> createState() => _LiveQuizAvailableScreenState();
}

class _LiveQuizAvailableScreenState extends State<LiveQuizAvailableScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LiveQuizProvider>().loadActiveLiveQuizzes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<LiveQuizProvider>(
        builder: (context, liveQuizProvider, _) {
          return Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary,
                      AppColors.primary.withOpacity(0.7),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(10),
                      child: const Icon(
                        Icons.quiz,
                        size: 24,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Quiz Tersedia',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: liveQuizProvider.isLoading
                    ? const LoadingWidget()
                    : liveQuizProvider.activeLiveQuizzes.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.quiz_outlined,
                                  size: 80,
                                  color: AppColors.textSecondary
                                      .withOpacity(0.3),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Tidak Ada Quiz',
                                  style: AppTextStyles.heading3,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Belum ada quiz yang tersedia saat ini',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount:
                                liveQuizProvider.activeLiveQuizzes.length,
                            itemBuilder: (context, index) {
                              final quiz =
                                  liveQuizProvider.activeLiveQuizzes[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _buildQuizCard(context, quiz),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuizCard(BuildContext context, dynamic quiz) {
    final now = DateTime.now();
    final isStarted = now.isAfter(quiz.startTime);
    final isEnded = now.isAfter(quiz.endTime);
    final timeRemaining = quiz.endTime.difference(now);
    final timeRemainingText = timeRemaining.inMinutes > 0
        ? '${timeRemaining.inMinutes} menit lagi'
        : 'Waktu habis';

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quiz.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        quiz.description,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isEnded
                        ? AppColors.danger
                        : isStarted
                            ? Colors.orange
                            : AppColors.success,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isEnded
                        ? 'Selesai'
                        : isStarted
                            ? 'Sedang Berjalan'
                            : 'Akan Datang',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.help_outline,
                        size: 14,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${quiz.questions.length} Soal',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.star,
                        size: 14,
                        color: AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${quiz.totalPoints} Poin',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!isEnded)
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.info.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 14,
                            color: AppColors.info,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            timeRemainingText,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.info,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (isStarted)
                    ElevatedButton(
                      onPressed: () {
                        _showParticipationDialog(context, quiz);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                      ),
                      child: const Text('Ikuti',
                          style: TextStyle(fontSize: 12)),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _showParticipationDialog(BuildContext context, dynamic quiz) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ikuti Quiz'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(quiz.title),
            const SizedBox(height: 16),
            const Text('Pilih cara mengikuti quiz:'),
          ],
        ),
        actions: [
          if (quiz.allowIndividualParticipation)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _startQuiz(context, quiz, 'individual', null);
              },
              child: const Text('Individual'),
            ),
          if (quiz.allowGroupParticipation)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _showGroupSelectionDialog(context, quiz);
              },
              child: const Text('Kelompok'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }

  void _showGroupSelectionDialog(BuildContext context, dynamic quiz) {
    final groupProvider = context.read<GroupProvider>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Kelompok'),
        content: Consumer<GroupProvider>(
          builder: (context, provider, _) {
            if (provider.userGroups.isEmpty) {
              return const Text('Anda tidak memiliki kelompok');
            }

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: provider.userGroups.map((group) {
                  return ListTile(
                    title: Text(group.name),
                    onTap: () {
                      Navigator.pop(context);
                      _startQuiz(context, quiz, 'group', group.id);
                    },
                  );
                }).toList(),
              ),
            );
          },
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

  void _startQuiz(BuildContext context, dynamic quiz, String type,
      String? groupId) {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User tidak ditemukan')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LiveQuizTakeScreen(
          quiz: quiz,
          participationType: type,
          groupId: groupId,
          userId: user.uid,
          userName: user.fullName,
        ),
      ),
    );
  }
}
