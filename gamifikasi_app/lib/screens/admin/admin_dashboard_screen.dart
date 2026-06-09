import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/competition_provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/live_quiz_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/question_provider.dart';
import '../../services/challenge_service.dart';
import '../../services/competition_service.dart';
import '../../services/question_service.dart';
import '../../models/challenge_model.dart';
import '../../models/competition_model.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/challenge_card.dart';
import 'live_quiz_list_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _initializeData() {
    context.read<ChallengeProvider>().loadChallenges();
    context.read<CompetitionProvider>().loadCompetitions();
    context.read<GroupProvider>().getAllGroups();
    context.read<LiveQuizProvider>().loadAllLiveQuizzes();
    context.read<UserProvider>().getAllUsers();
    context.read<QuestionProvider>().loadQuestions();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(authProvider),
      drawer: _buildAdminDrawer(),
      body: Column(
        children: [
          _buildHeaderCard(authProvider),
          Expanded(
            child: Column(
              children: [
                _buildTabBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildDashboardTab(context),
                      _buildChallengesTab(),
                      _buildQuestionsTab(),
                      _buildCompetitionsTab(),
                      _buildLiveQuizzesTab(),
                      _buildGroupsTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(AuthProvider authProvider) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      title: const Text('Admin Panel'),
      titleTextStyle: AppTextStyles.heading3.copyWith(
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: IconButton(
            icon: Container(
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(10),
              child: const Icon(
                Icons.logout,
                color: AppColors.danger,
                size: 20,
              ),
            ),
            onPressed: () => _showLogoutDialog(authProvider),
          ),
        ),
      ],
    );
  }

  void _showLogoutDialog(AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await authProvider.logout();
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        labelStyle: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: AppTextStyles.bodyMedium,
        splashFactory: NoSplash.splashFactory,
        tabs: const [
          Tab(icon: Icon(Icons.home), text: 'Dashboard'),
          Tab(icon: Icon(Icons.quiz), text: 'Tantangan'),
          Tab(icon: Icon(Icons.help), text: 'Pertanyaan'),
          Tab(icon: Icon(Icons.sports_esports), text: 'Kompetisi'),
          Tab(icon: Icon(Icons.lightbulb), text: 'Cerdas Cermat'),
          Tab(icon: Icon(Icons.people), text: 'Kelompok'),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(AuthProvider authProvider) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.15),
                width: 1,
              ),
            ),
            padding: const EdgeInsets.all(14),
            child: const Icon(
              Icons.admin_panel_settings,
              size: 32,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat datang kembali',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  authProvider.currentUser?.fullName ?? 'Admin',
                  style: AppTextStyles.heading3.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Administrator Panel',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminDrawer() {
    final navigationItems = [
      {'icon': Icons.home, 'label': 'Dashboard', 'index': 0},
      {'icon': Icons.quiz, 'label': 'Tantangan', 'index': 1},
      {'icon': Icons.sports_esports, 'label': 'Kompetisi', 'index': 3},
      {'icon': Icons.lightbulb, 'label': 'Cerdas Cermat', 'index': 4},
      {'icon': Icons.people, 'label': 'Kelompok', 'index': 5},
    ];

    return Drawer(
      width: 280,
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withValues(alpha: 0.8),
                  ],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 48, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: const Icon(
                      Icons.admin_panel_settings,
                      size: 36,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Admin Panel',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Menu Manajemen',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemCount: navigationItems.length,
                itemBuilder: (context, index) {
                  final item = navigationItems[index] as Map<String, dynamic>;
                  final isSelected =
                      _tabController.index == item['index'] as int;

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary.withValues(alpha: 0.25)
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        leading: Icon(
                          item['icon'] as IconData,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          size: 22,
                        ),
                        title: Text(
                          item['label'] as String,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                            fontSize: 14,
                          ),
                        ),
                        selected: isSelected,
                        onTap: () {
                          _tabController.animateTo(item['index'] as int);
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.info.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  leading: Icon(
                    Icons.info_outline,
                    color: AppColors.info,
                    size: 22,
                  ),
                  title: const Text(
                    'Versi 1.0.0',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardTab(BuildContext context) {
    return Consumer3<ChallengeProvider, CompetitionProvider, LiveQuizProvider>(
      builder:
          (
            context,
            challengeProvider,
            competitionProvider,
            liveQuizProvider,
            _,
          ) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ringkasan Konten',
                    style: AppTextStyles.heading3.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Tantangan',
                          '${challengeProvider.challenges.length}',
                          Icons.quiz,
                          AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildStatCard(
                          'Kompetisi',
                          '${competitionProvider.competitions.length}',
                          Icons.sports_esports,
                          AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Cerdas Cermat',
                          '${liveQuizProvider.liveQuizzes.length}',
                          Icons.lightbulb,
                          AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _buildSectionHeader('Tantangan Terbaru', Icons.quiz_outlined),
                  const SizedBox(height: 14),
                  _buildLatestChallenges(challengeProvider),
                  const SizedBox(height: 32),
                  _buildSectionHeader(
                    'Kompetisi Aktif',
                    Icons.sports_esports_outlined,
                  ),
                  const SizedBox(height: 14),
                  _buildActiveCompetitions(competitionProvider),
                  const SizedBox(height: 32),
                  _buildSectionHeader(
                    'Cerdas Cermat Terbaru',
                    Icons.lightbulb_outlined,
                  ),
                  const SizedBox(height: 14),
                  _buildRecentLiveQuizzes(liveQuizProvider),
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
    );
  }



  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.15),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 22, color: AppColors.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.heading3.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildLatestChallenges(ChallengeProvider challengeProvider) {
    if (challengeProvider.isLoading) {
      return const LoadingWidget();
    }

    if (challengeProvider.challenges.isEmpty) {
      return const EmptyStateWidget(
        title: 'Tidak Ada Tantangan',
        message: 'Buat tantangan baru untuk siswa Anda',
        icon: Icons.quiz_outlined,
      );
    }

    final latestChallenges = challengeProvider.challenges.take(3).toList();

    return Column(
      children: List.generate(
        latestChallenges.length,
        (index) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: ChallengeCard(
            challenge: latestChallenges[index],
            onTap: () {
              _tabController.animateTo(1);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildActiveCompetitions(CompetitionProvider competitionProvider) {
    if (competitionProvider.isLoading) {
      return const LoadingWidget();
    }

    if (competitionProvider.competitions.isEmpty) {
      return const EmptyStateWidget(
        title: 'Tidak Ada Kompetisi',
        message: 'Buat kompetisi baru untuk melibatkan siswa',
        icon: Icons.sports_esports_outlined,
      );
    }

    final activeCompetitions = competitionProvider.competitions
        .take(3)
        .toList();

    return Column(
      children: List.generate(activeCompetitions.length, (index) {
        final comp = activeCompetitions[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.grey.withValues(alpha: 0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        comp.title,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.success.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        comp.status,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  comp.description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.people,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${comp.registeredCount}/${comp.quota} peserta',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildRecentLiveQuizzes(LiveQuizProvider liveQuizProvider) {
    if (liveQuizProvider.isLoading) {
      return const LoadingWidget();
    }

    if (liveQuizProvider.liveQuizzes.isEmpty) {
      return const EmptyStateWidget(
        title: 'Tidak Ada Cerdas Cermat',
        message: 'Buat sesi Cerdas Cermat baru untuk kelas Anda',
        icon: Icons.lightbulb_outlined,
      );
    }

    final recentQuizzes = liveQuizProvider.liveQuizzes.take(3).toList();

    return Column(
      children: List.generate(recentQuizzes.length, (index) {
        final quiz = recentQuizzes[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.grey.withValues(alpha: 0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        quiz.title,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: quiz.isActive
                            ? AppColors.success.withValues(alpha: 0.15)
                            : AppColors.warning.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: quiz.isActive
                              ? AppColors.success.withValues(alpha: 0.2)
                              : AppColors.warning.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        quiz.isActive ? 'Aktif' : 'Tidak Aktif',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: quiz.isActive
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  quiz.description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.help_outline,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${quiz.questions.length} pertanyaan',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildChallengesTab() {
    return Consumer<ChallengeProvider>(
      builder: (context, challengeProvider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Daftar Tantangan',
                    style: AppTextStyles.heading3.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (challengeProvider.challenges.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${challengeProvider.challenges.length}',
                        style: AppTextStyles.bodySmall.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showChallengeForm(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Tantangan Baru'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (challengeProvider.isLoading)
                const LoadingWidget()
              else if (challengeProvider.challenges.isEmpty)
                const EmptyStateWidget(
                  title: 'Tidak Ada Tantangan',
                  message: 'Buat tantangan pertama Anda sekarang',
                  icon: Icons.quiz_outlined,
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: challengeProvider.challenges.length,
                  itemBuilder: (context, index) {
                    final challenge = challengeProvider.challenges[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.1),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      challenge.title,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_vert),
                                    iconColor: AppColors.textSecondary,
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        _showChallengeForm(context, challenge);
                                      } else if (value == 'delete') {
                                        _deleteChallenge(context, challenge.id);
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(Icons.edit, size: 18),
                                            SizedBox(width: 8),
                                            Text('Edit'),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(Icons.delete, size: 18, color: AppColors.danger),
                                            SizedBox(width: 8),
                                            Text('Hapus', style: TextStyle(color: AppColors.danger)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.warning
                                          .withValues(alpha: 0.15),
                                      borderRadius:
                                          BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.star,
                                          size: 14,
                                          color: AppColors.warning,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${challenge.pointsValue} pts',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.warning,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.code,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        challenge.language.toUpperCase(),
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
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
        );
      },
    );
  }

  Widget _buildCompetitionsTab() {
    return Consumer<CompetitionProvider>(
      builder: (context, competitionProvider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showCompetitionForm(context);
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Kompetisi'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (competitionProvider.isLoading)
                const LoadingWidget()
              else if (competitionProvider.competitions.isEmpty)
                const Center(
                  child: EmptyStateWidget(
                    title: 'Tidak Ada Kompetisi',
                    message: 'Klik tombol di atas untuk membuat kompetisi',
                    icon: Icons.sports_esports_outlined,
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: competitionProvider.competitions.length,
                  itemBuilder: (context, index) {
                    final competition = competitionProvider.competitions[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      competition.title,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    color: AppColors.primary,
                                    onPressed: () {
                                      _showCompetitionEditForm(context, competition);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    color: AppColors.danger,
                                    onPressed: () async {
                                      await _deleteCompetition(
                                        context,
                                        competition.id,
                                      );
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                competition.description,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.people,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${competition.registeredCount}/${competition.quota}',
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.quiz,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${competition.questionIds.length} Pertanyaan',
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withValues(
                                        alpha: 0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      competition.status,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    _showCompetitionDetailsSheet(
                                      context,
                                      competition,
                                    );
                                  },
                                  icon: const Icon(Icons.manage_search, size: 18),
                                  label: const Text('Kelola Pertanyaan'),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                                    foregroundColor: AppColors.primary,
                                  ),
                                ),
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
        );
      },
    );
  }

  Widget _buildGroupsTab() {
    return Consumer<GroupProvider>(
      builder: (context, groupProvider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showGroupForm(context);
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Buat Kelompok'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Consumer<GroupProvider>(
                builder: (context, groupProvider, _) {
                  if (groupProvider.isLoading) {
                    return const LoadingWidget();
                  }

                  if (groupProvider.allGroups.isEmpty) {
                    return const Center(
                      child: EmptyStateWidget(
                        title: 'Tidak Ada Kelompok',
                        message: 'Buat kelompok baru untuk mulai',
                        icon: Icons.people_outline,
                      ),
                    );
                  }

                  final groups = groupProvider.allGroups;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: groups.length,
                    itemBuilder: (context, index) {
                      final group = groups[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        group.name,
                                        style: AppTextStyles.bodyMedium
                                            .copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      color: AppColors.primary,
                                      onPressed: () {
                                        _showGroupForm(context, group);
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      color: AppColors.danger,
                                      onPressed: () async {
                                        await _deleteGroup(context, group.id);
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  group.description,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.people,
                                            size: 16,
                                            color: AppColors.textSecondary,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              '${group.memberIds.length}/${group.maxMembers} anggota',
                                              style: AppTextStyles.bodySmall,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        _showMemberManagementSheet(
                                          context,
                                          group,
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.group_add,
                                        size: 18,
                                      ),
                                      label: const Text('Kelola'),
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        backgroundColor: AppColors.primary
                                            .withValues(alpha: 0.2),
                                        foregroundColor: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showChallengeForm(BuildContext context, [dynamic existingChallenge]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ChallengeFormSheet(existingChallenge: existingChallenge),
    );
  }

  void _showCompetitionForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _CompetitionFormSheet(),
    );
  }

  void _showGroupForm(BuildContext context, [dynamic existingGroup]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _GroupFormSheet(existingGroup: existingGroup),
    );
  }

  void _showMemberManagementSheet(BuildContext context, dynamic group) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _GroupMemberManagementSheet(group: group),
    );
  }

  void _showCompetitionDetailsSheet(BuildContext context, dynamic competition) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _CompetitionDetailsSheet(competition: competition),
    );
  }

  void _showCompetitionEditForm(BuildContext context, dynamic competition) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _CompetitionEditSheet(competition: competition),
    );
  }

  Future<void> _deleteChallenge(
    BuildContext context,
    String challengeId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tantangan'),
        content: const Text('Apakah Anda yakin ingin menghapus tantangan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final challengeService = ChallengeService();
      final challengeProvider = context.read<ChallengeProvider>();
      await challengeService.deleteChallenge(challengeId);
      challengeProvider.loadChallenges();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tantangan berhasil dihapus')),
        );
      }
    }
  }

  Future<void> _deleteCompetition(
    BuildContext context,
    String competitionId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kompetisi'),
        content: const Text('Apakah Anda yakin ingin menghapus kompetisi ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final competitionService = CompetitionService();
      final competitionProvider = context.read<CompetitionProvider>();
      await competitionService.deleteCompetition(competitionId);
      competitionProvider.loadCompetitions();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kompetisi berhasil dihapus')),
        );
      }
    }
  }

  Future<void> _deleteGroup(BuildContext context, String groupId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kelompok'),
        content: const Text('Apakah Anda yakin ingin menghapus kelompok ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await context.read<GroupProvider>().deleteGroup(groupId);
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kelompok berhasil dihapus')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal menghapus kelompok')),
          );
        }
      }
    }
  }

  Widget _buildQuestionsTab() {
    return Consumer<QuestionProvider>(
      builder: (context, questionProvider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showQuestionForm(context);
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Buat Pertanyaan Baru'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (questionProvider.isLoading)
                const LoadingWidget()
              else if (questionProvider.questions.isEmpty)
                const Center(
                  child: EmptyStateWidget(
                    title: 'Tidak Ada Pertanyaan',
                    message: 'Klik tombol di atas untuk membuat pertanyaan baru',
                    icon: Icons.help_outline,
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: questionProvider.questions.length,
                  itemBuilder: (context, index) {
                    final question = questionProvider.questions[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      question.title,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    color: AppColors.primary,
                                    onPressed: () {
                                      _showQuestionForm(context, question);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    color: AppColors.danger,
                                    onPressed: () async {
                                      await _deleteQuestion(
                                        context,
                                        question.id,
                                      );
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                question.description,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        size: 16,
                                        color: AppColors.warning,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${question.pointsValue} pts',
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      question.difficulty,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.success
                                          .withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      question.subject,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ),
                                ],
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
        );
      },
    );
  }

  void _showQuestionForm(BuildContext context, [dynamic existingQuestion]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _QuestionFormSheet(existingQuestion: existingQuestion),
    );
  }

  Future<void> _deleteQuestion(
    BuildContext context,
    String questionId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pertanyaan'),
        content: const Text('Apakah Anda yakin ingin menghapus pertanyaan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final questionService = QuestionService();
      await questionService.deleteQuestion(questionId);
      context.read<QuestionProvider>().loadQuestions();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pertanyaan berhasil dihapus')),
        );
      }
    }
  }

  Widget _buildLiveQuizzesTab() {
    return const LiveQuizListScreen();
  }
}

class _QuestionFormSheet extends StatefulWidget {
  final dynamic existingQuestion;

  const _QuestionFormSheet({this.existingQuestion});

  @override
  State<_QuestionFormSheet> createState() => _QuestionFormSheetState();
}

class _QuestionFormSheetState extends State<_QuestionFormSheet> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _questionTextController = TextEditingController();
  final _correctAnswerController = TextEditingController();
  final _option1Controller = TextEditingController();
  final _option2Controller = TextEditingController();
  final _option3Controller = TextEditingController();
  final _option4Controller = TextEditingController();

  String _selectedDifficulty = 'easy';
  String _selectedQuestionType = 'multiple_choice';
  String _selectedSubject = 'physics';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingQuestion != null) {
      _titleController.text = widget.existingQuestion.title;
      _descriptionController.text = widget.existingQuestion.description;
      _questionTextController.text = widget.existingQuestion.questionText;
      _correctAnswerController.text = widget.existingQuestion.correctAnswer;
      _selectedDifficulty = widget.existingQuestion.difficulty;
      _selectedQuestionType = widget.existingQuestion.questionType;
      _selectedSubject = widget.existingQuestion.subject;

      final options = widget.existingQuestion.options as List<dynamic>;
      if (options.isNotEmpty) _option1Controller.text = options[0];
      if (options.length > 1) _option2Controller.text = options[1];
      if (options.length > 2) _option3Controller.text = options[2];
      if (options.length > 3) _option4Controller.text = options[3];
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _questionTextController.dispose();
    _correctAnswerController.dispose();
    _option1Controller.dispose();
    _option2Controller.dispose();
    _option3Controller.dispose();
    _option4Controller.dispose();
    super.dispose();
  }

  int _getPointsFromDifficulty(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return 10;
      case 'medium':
        return 25;
      case 'hard':
        return 50;
      case 'expert':
        return 100;
      default:
        return 10;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.existingQuestion != null ? 'Edit Pertanyaan' : 'Buat Pertanyaan Baru',
            style: AppTextStyles.heading3,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: 'Judul Pertanyaan',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descriptionController,
            decoration: InputDecoration(
              labelText: 'Deskripsi',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _questionTextController,
            decoration: InputDecoration(
              labelText: 'Teks Pertanyaan',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedQuestionType,
            items: [
              'multiple_choice',
              'short_answer',
              'essay',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (value) {
              setState(() => _selectedQuestionType = value ?? 'multiple_choice');
            },
            decoration: InputDecoration(
              labelText: 'Tipe Pertanyaan',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_selectedQuestionType == 'multiple_choice') ...[
            TextField(
              controller: _option1Controller,
              decoration: InputDecoration(
                labelText: 'Opsi 1',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _option2Controller,
              decoration: InputDecoration(
                labelText: 'Opsi 2',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _option3Controller,
              decoration: InputDecoration(
                labelText: 'Opsi 3',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _option4Controller,
              decoration: InputDecoration(
                labelText: 'Opsi 4',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _correctAnswerController,
            decoration: InputDecoration(
              labelText: 'Jawaban Benar',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedDifficulty,
            items: [
              'easy',
              'medium',
              'hard',
              'expert',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (value) {
              setState(() => _selectedDifficulty = value ?? 'easy');
            },
            decoration: InputDecoration(
              labelText: 'Tingkat Kesulitan',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedSubject,
            items: [
              'physics',
              'chemistry',
              'biology',
              'mathematics',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (value) {
              setState(() => _selectedSubject = value ?? 'physics');
            },
            decoration: InputDecoration(
              labelText: 'Mata Pelajaran',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : () => _saveQuestion(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : Text(
                      widget.existingQuestion != null ? 'Update Pertanyaan' : 'Simpan Pertanyaan',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveQuestion() async {
    if (_titleController.text.isEmpty ||
        _questionTextController.text.isEmpty ||
        _correctAnswerController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field wajib diisi')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User tidak ditemukan')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final options = _selectedQuestionType == 'multiple_choice'
          ? [
              _option1Controller.text,
              _option2Controller.text,
              _option3Controller.text,
              _option4Controller.text,
            ]
          : <String>[];

      if (widget.existingQuestion != null) {
        final updatedQuestion = widget.existingQuestion.copyWith(
          title: _titleController.text,
          description: _descriptionController.text,
          questionText: _questionTextController.text,
          correctAnswer: _correctAnswerController.text,
          options: options,
          questionType: _selectedQuestionType,
          difficulty: _selectedDifficulty,
          pointsValue: _getPointsFromDifficulty(_selectedDifficulty),
          subject: _selectedSubject,
          updatedAt: DateTime.now(),
        );

        final success = await context.read<QuestionProvider>().updateQuestion(updatedQuestion);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pertanyaan berhasil diupdate!')),
          );
          Navigator.pop(context);
        }
      } else {
        final success = await context.read<QuestionProvider>().createQuestion(
          title: _titleController.text,
          description: _descriptionController.text,
          questionText: _questionTextController.text,
          correctAnswer: _correctAnswerController.text,
          options: options,
          questionType: _selectedQuestionType,
          difficulty: _selectedDifficulty,
          pointsValue: _getPointsFromDifficulty(_selectedDifficulty),
          createdBy: authProvider.currentUser!.uid,
          subject: _selectedSubject,
        );

        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pertanyaan berhasil dibuat!')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}

class _ChallengeFormSheet extends StatefulWidget {
  final dynamic existingChallenge;

  const _ChallengeFormSheet({this.existingChallenge});

  @override
  State<_ChallengeFormSheet> createState() => _ChallengeFormSheetState();
}

class _ChallengeFormSheetState extends State<_ChallengeFormSheet> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _expectedAnswerController = TextEditingController();
  String _selectedDifficulty = 'easy';
  String _selectedLanguage = 'physics';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingChallenge != null) {
      _titleController.text = widget.existingChallenge.title;
      _descriptionController.text = widget.existingChallenge.description;
      _expectedAnswerController.text = widget.existingChallenge.expectedAnswer;
      _selectedDifficulty = widget.existingChallenge.difficulty;
      _selectedLanguage = widget.existingChallenge.language;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _expectedAnswerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.existingChallenge != null ? 'Edit Tantangan' : 'Tambah Tantangan Baru',
            style: AppTextStyles.heading3,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: 'Judul Tantangan',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descriptionController,
            decoration: InputDecoration(
              labelText: 'Deskripsi',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _expectedAnswerController,
            decoration: InputDecoration(
              labelText: 'Jawaban yang Diharapkan',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            maxLines: 4,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedDifficulty,
            items: [
              'easy',
              'medium',
              'hard',
              'expert',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (value) {
              setState(() => _selectedDifficulty = value ?? 'easy');
            },
            decoration: InputDecoration(
              labelText: 'Kesulitan',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedLanguage,
            items: [
              'physics',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (value) {
              setState(() => _selectedLanguage = value ?? 'physics');
            },
            decoration: InputDecoration(
              labelText: 'Mata Pelajaran',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : () => _saveChallenge(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : Text(
                      widget.existingChallenge != null ? 'Update Tantangan' : 'Simpan Tantangan',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveChallenge() async {
    if (_titleController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _expectedAnswerController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Semua field harus diisi')));
      return;
    }

    final authProvider = context.read<AuthProvider>();
    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User tidak ditemukan')));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final challengeService = ChallengeService();

      if (widget.existingChallenge != null) {
        final updatedChallenge = widget.existingChallenge.copyWith(
          title: _titleController.text,
          description: _descriptionController.text,
          content: _descriptionController.text,
          expectedAnswer: _expectedAnswerController.text,
          difficulty: _selectedDifficulty,
          pointsValue: _getDifficultyPoints(_selectedDifficulty),
          language: _selectedLanguage,
          updatedAt: DateTime.now(),
        );

        final success = await challengeService.updateChallenge(updatedChallenge);
        if (success && mounted) {
          context.read<ChallengeProvider>().loadChallenges();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tantangan berhasil diupdate!')),
          );
          Navigator.pop(context);
        }
      } else {
        final challenge = ChallengeModel(
          id: '',
          title: _titleController.text,
          description: _descriptionController.text,
          content: _descriptionController.text,
          expectedAnswer: _expectedAnswerController.text,
          difficulty: _selectedDifficulty,
          pointsValue: _getDifficultyPoints(_selectedDifficulty),
          createdBy: authProvider.currentUser!.uid,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          totalSubmissions: 0,
          successfulSubmissions: 0,
          tags: [],
          language: _selectedLanguage,
          isActive: true,
        );

        final success = await challengeService.createChallenge(challenge);
        if (success && mounted) {
          context.read<ChallengeProvider>().loadChallenges();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tantangan berhasil ditambahkan!')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  int _getDifficultyPoints(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return 10;
      case 'medium':
        return 25;
      case 'hard':
        return 50;
      case 'expert':
        return 100;
      default:
        return 10;
    }
  }
}

class _CompetitionFormSheet extends StatefulWidget {
  const _CompetitionFormSheet();

  @override
  State<_CompetitionFormSheet> createState() => _CompetitionFormSheetState();
}

class _CompetitionFormSheetState extends State<_CompetitionFormSheet> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _individualQuotaController = TextEditingController();
  final _groupQuotaController = TextEditingController();
  late DateTime _startDate;
  late DateTime _startTime;
  late DateTime _endDate;
  late DateTime _endTime;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = now.add(const Duration(days: 1));
    _startTime = DateTime(now.year, now.month, now.day, 9, 0);
    _endDate = _startDate.add(const Duration(days: 30));
    _endTime = DateTime(_endDate.year, _endDate.month, _endDate.day, 17, 0);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _individualQuotaController.dispose();
    _groupQuotaController.dispose();
    super.dispose();
  }

  Future<void> _selectStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _startDate = date;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 30));
        }
      });
    }
  }

  Future<void> _selectStartTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startTime),
    );
    if (time != null) {
      setState(() {
        _startTime = DateTime(
          _startDate.year,
          _startDate.month,
          _startDate.day,
          time.hour,
          time.minute,
        );
      });
    }
  }

  Future<void> _selectEndDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _endDate = date;
      });
    }
  }

  Future<void> _selectEndTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_endTime),
    );
    if (time != null) {
      setState(() {
        _endTime = DateTime(
          _endDate.year,
          _endDate.month,
          _endDate.day,
          time.hour,
          time.minute,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Buat Kompetisi Baru', style: AppTextStyles.heading3),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: 'Nama Kompetisi',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descriptionController,
            decoration: InputDecoration(
              labelText: 'Deskripsi',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _individualQuotaController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Kuota Individu',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _groupQuotaController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Kuota Kelompok',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Tanggal dan Waktu Mulai',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ListTile(
                  title: Text(
                    '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                    style: AppTextStyles.bodySmall,
                  ),
                  subtitle: const Text('Tanggal Mulai'),
                  trailing: const Icon(Icons.calendar_today, size: 20),
                  onTap: _selectStartDate,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: Colors.grey, width: 0.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ListTile(
                  title: Text(
                    '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}',
                    style: AppTextStyles.bodySmall,
                  ),
                  subtitle: const Text('Waktu Mulai'),
                  trailing: const Icon(Icons.access_time, size: 20),
                  onTap: _selectStartTime,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: Colors.grey, width: 0.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Tanggal dan Waktu Berakhir',
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ListTile(
                  title: Text(
                    '${_endDate.day}/${_endDate.month}/${_endDate.year}',
                    style: AppTextStyles.bodySmall,
                  ),
                  subtitle: const Text('Tanggal Berakhir'),
                  trailing: const Icon(Icons.calendar_today, size: 20),
                  onTap: _selectEndDate,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: Colors.grey, width: 0.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ListTile(
                  title: Text(
                    '${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}',
                    style: AppTextStyles.bodySmall,
                  ),
                  subtitle: const Text('Waktu Berakhir'),
                  trailing: const Icon(Icons.access_time, size: 20),
                  onTap: _selectEndTime,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: Colors.grey, width: 0.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : () => _saveCompetition(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Text(
                      'Buat Kompetisi',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveCompetition() async {
    if (_nameController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _individualQuotaController.text.isEmpty ||
        _groupQuotaController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Semua field harus diisi')));
      return;
    }

    final individualQuota = int.tryParse(_individualQuotaController.text);
    final groupQuota = int.tryParse(_groupQuotaController.text);
    
    if (individualQuota == null || individualQuota < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kuota individu harus berupa angka non-negatif')),
      );
      return;
    }
    
    if (groupQuota == null || groupQuota < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kuota kelompok harus berupa angka non-negatif')),
      );
      return;
    }
    
    final totalQuota = individualQuota + groupQuota;
    if (totalQuota <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Total kuota harus lebih dari 0')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User tidak ditemukan')));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final competitionService = CompetitionService();
      final now = DateTime.now();
      
      final competitionStartDateTime = DateTime(
        _startDate.year,
        _startDate.month,
        _startDate.day,
        _startTime.hour,
        _startTime.minute,
      );
      
      final competitionEndDateTime = DateTime(
        _endDate.year,
        _endDate.month,
        _endDate.day,
        _endTime.hour,
        _endTime.minute,
      );
      
      String competitionType = 'individual';
      if (groupQuota > 0 && individualQuota == 0) {
        competitionType = 'group';
      } else if (groupQuota > 0 && individualQuota > 0) {
        competitionType = 'mixed';
      }
      
      final competition = CompetitionModel(
        id: '',
        title: _nameController.text,
        description: _descriptionController.text,
        quota: totalQuota,
        registeredCount: 0,
        individualQuota: individualQuota,
        groupQuota: groupQuota,
        individualRegisteredCount: 0,
        groupRegisteredCount: 0,
        startDate: competitionStartDateTime,
        endDate: competitionEndDateTime,
        status: 'upcoming',
        createdBy: authProvider.currentUser!.uid,
        createdAt: now,
        registeredUsers: [],
        registeredGroups: [],
        competitionType: competitionType,
        maxTeamSize: 1,
      );

      final success = await competitionService.createCompetition(competition);
      if (success) {
        if (mounted) {
          context.read<CompetitionProvider>().loadCompetitions();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kompetisi berhasil dibuat!')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}

class _GroupFormSheet extends StatefulWidget {
  final dynamic existingGroup;

  const _GroupFormSheet({this.existingGroup});

  @override
  State<_GroupFormSheet> createState() => _GroupFormSheetState();
}

class _GroupFormSheetState extends State<_GroupFormSheet> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _maxMembersController = TextEditingController(text: '5');
  List<String> _selectedMemberIds = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingGroup != null) {
      _nameController.text = widget.existingGroup.name;
      _descriptionController.text = widget.existingGroup.description;
      _maxMembersController.text = widget.existingGroup.maxMembers.toString();
      _selectedMemberIds = List.from(widget.existingGroup.memberIds);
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
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        final studentUsers = userProvider.allUsers
            .where((user) => user.role == 'student')
            .toList();

        return SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.existingGroup != null ? 'Edit Kelompok' : 'Buat Kelompok Baru',
                style: AppTextStyles.heading3,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nama Kelompok',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _maxMembersController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Max Anggota',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Pilih Anggota (${_selectedMemberIds.length}/${_maxMembersController.text.isEmpty ? 0 : _maxMembersController.text})',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              if (userProvider.isLoading)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                )
              else if (studentUsers.isEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Tidak ada siswa terdaftar',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.textSecondary.withValues(alpha: 0.2),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: studentUsers.length,
                    itemBuilder: (context, index) {
                      final student = studentUsers[index];
                      final isSelected = _selectedMemberIds.contains(student.uid);
                      return CheckboxListTile(
                        title: Text(
                          student.fullName,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          student.email,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        value: isSelected,
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              _selectedMemberIds.add(student.uid);
                            } else {
                              _selectedMemberIds.remove(student.uid);
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : () => _saveGroup(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Text(
                          widget.existingGroup != null ? 'Update Kelompok' : 'Buat Kelompok',
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveGroup() async {
    if (_nameController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _maxMembersController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Semua field harus diisi')));
      return;
    }

    final maxMembers = int.tryParse(_maxMembersController.text);
    if (maxMembers == null || maxMembers <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Max anggota harus berupa angka positif')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('User tidak ditemukan')));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      if (widget.existingGroup != null) {
        final updatedGroup = widget.existingGroup.copyWith(
          name: _nameController.text,
          description: _descriptionController.text,
          maxMembers: maxMembers,
          memberIds: _selectedMemberIds,
        );
        final success = await context.read<GroupProvider>().updateGroup(updatedGroup);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kelompok berhasil diupdate!')),
          );
          Navigator.pop(context);
        }
      } else {
        final success = await context.read<GroupProvider>().createGroup(
          name: _nameController.text,
          description: _descriptionController.text,
          leaderId: authProvider.currentUser!.uid,
          memberIds: _selectedMemberIds,
          maxMembers: maxMembers,
        );

        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kelompok berhasil dibuat!')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}

class _GroupMemberManagementSheet extends StatefulWidget {
  final dynamic group;

  const _GroupMemberManagementSheet({required this.group});

  @override
  State<_GroupMemberManagementSheet> createState() =>
      _GroupMemberManagementSheetState();
}

class _GroupMemberManagementSheetState
    extends State<_GroupMemberManagementSheet> {
  late List<String> _currentMembers;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _currentMembers = List.from(widget.group.memberIds);
  }

  String? _getUserName(String userId, UserProvider userProvider) {
    try {
      final user = userProvider.allUsers.firstWhere((u) => u.uid == userId);
      return user.fullName;
    } catch (e) {
      return 'Anggota Tidak Ditemukan';
    }
  }

  Future<void> _removeMember(String memberId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Anggota'),
        content: const Text('Apakah Anda yakin ingin menghapus anggota ini dari kelompok?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isUpdating = true);
      final groupProvider = context.read<GroupProvider>();
      try {
        final success = await groupProvider.removeMemberFromGroup(
          widget.group.id,
          memberId,
        );
        if (success && mounted) {
          setState(() {
            _currentMembers.remove(memberId);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Anggota berhasil dihapus')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isUpdating = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        final allStudents = userProvider.allUsers
            .where((user) => user.role == 'student')
            .toList();
        final availableStudents = allStudents
            .where((user) => !_currentMembers.contains(user.uid))
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Kelola Anggota Kelompok',
                      style: AppTextStyles.heading3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Anggota: ${_currentMembers.length}/${widget.group.maxMembers}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (_currentMembers.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daftar Anggota Saat Ini',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(_currentMembers.length, (index) {
                      final memberId = _currentMembers[index];
                      final memberName = _getUserName(memberId, userProvider);
                      final isLeader = memberId == widget.group.leaderId;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isLeader
                                ? AppColors.primary.withValues(alpha: 0.1)
                                : Colors.grey.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isLeader
                                  ? AppColors.primary.withValues(alpha: 0.3)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor:
                                          isLeader ? AppColors.primary : AppColors.primary.withValues(alpha: 0.3),
                                      child: Icon(
                                        isLeader ? Icons.star : Icons.person,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            memberName ?? 'Unknown',
                                            style: AppTextStyles.bodySmall
                                                .copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (isLeader)
                                            Text(
                                              'Ketua Kelompok',
                                              style: AppTextStyles.bodySmall
                                                  .copyWith(
                                                color: AppColors.primary,
                                                fontSize: 11,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!isLeader)
                                IconButton(
                                  icon: const Icon(Icons.close),
                                  color: AppColors.danger,
                                  iconSize: 20,
                                  onPressed: _isUpdating
                                      ? null
                                      : () => _removeMember(memberId),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              if (availableStudents.isNotEmpty &&
                  _currentMembers.length < widget.group.maxMembers)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Divider(
                      color: AppColors.textSecondary.withValues(alpha: 0.2),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Tambah Anggota',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(availableStudents.length, (index) {
                      final student = availableStudents[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ElevatedButton.icon(
                          onPressed: _isUpdating
                              ? null
                              : () async {
                                  setState(() => _isUpdating = true);
                                  try {
                                    final success = await context
                                        .read<GroupProvider>()
                                        .addMemberToGroup(
                                          widget.group.id,
                                          student.uid,
                                        );
                                    if (success && mounted) {
                                      setState(() {
                                        _currentMembers.add(student.uid);
                                      });
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${student.fullName} berhasil ditambahkan',
                                          ),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(content: Text('Error: $e')),
                                      );
                                    }
                                  } finally {
                                    if (mounted) {
                                      setState(() => _isUpdating = false);
                                    }
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 10),
                            backgroundColor: AppColors.primary
                                .withValues(alpha: 0.2),
                            foregroundColor: AppColors.primary,
                          ),
                          icon: const Icon(Icons.add, size: 18),
                          label: Expanded(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        student.fullName,
                                        style: AppTextStyles.bodySmall
                                            .copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        student.email,
                                        style: AppTextStyles.bodySmall
                                            .copyWith(
                                          fontSize: 10,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                )
              else if (availableStudents.isEmpty &&
                  _currentMembers.length >= widget.group.maxMembers)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Kelompok sudah penuh',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CompetitionDetailsSheet extends StatefulWidget {
  final dynamic competition;

  const _CompetitionDetailsSheet({required this.competition});

  @override
  State<_CompetitionDetailsSheet> createState() =>
      _CompetitionDetailsSheetState();
}

class _CompetitionDetailsSheetState extends State<_CompetitionDetailsSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<String> _selectedQuestionIds;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _selectedQuestionIds = List.from(widget.competition.questionIds ?? []);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _saveChallenges() async {
    setState(() => _isSaving = true);
    final competitionService = CompetitionService();
    final oldIds = Set<String>.from(widget.competition.questionIds ?? []);
    final newIds = Set<String>.from(_selectedQuestionIds);

    try {
      for (String id in oldIds.difference(newIds)) {
        await competitionService.removeQuestionFromCompetition(
          competitionId: widget.competition.id,
          questionId: id,
        );
      }

      for (String id in newIds.difference(oldIds)) {
        await competitionService.addQuestionToCompetition(
          competitionId: widget.competition.id,
          questionId: id,
        );
      }

      if (mounted) {
        context.read<CompetitionProvider>().loadCompetitions();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pertanyaan berhasil diperbarui')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kelola Kompetisi',
                              style: AppTextStyles.heading3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.competition.title,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(text: 'Pertanyaan', icon: Icon(Icons.quiz)),
                    Tab(text: 'Individual', icon: Icon(Icons.person)),
                    Tab(text: 'Kelompok', icon: Icon(Icons.group)),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildChallengesTab(),
                _buildIndividualTab(),
                _buildGroupsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChallengesTab() {
    return Consumer<QuestionProvider>(
      builder: (context, questionProvider, _) {
        if (questionProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final questions = questionProvider.questions;

        if (questions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.quiz_outlined,
                  size: 64,
                  color: AppColors.textSecondary.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Tidak ada pertanyaan',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Buat pertanyaan baru di tab Pertanyaan',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Pilih pertanyaan yang ingin dimasukkan ke kompetisi ini',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Pertanyaan Tersedia (${_selectedQuestionIds.length}/${questions.length})',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ...questions.map<Widget>((question) {
                final isSelected =
                    _selectedQuestionIds.contains(question.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedQuestionIds.remove(question.id);
                        } else {
                          _selectedQuestionIds.add(question.id);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.1)
                            : Colors.grey.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: isSelected,
                            onChanged: (value) {
                              setState(() {
                                if (value == true) {
                                  _selectedQuestionIds.add(question.id);
                                } else {
                                  _selectedQuestionIds
                                      .remove(question.id);
                                }
                              });
                            },
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  question.title,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.warning
                                            .withValues(alpha: 0.2),
                                        borderRadius:
                                            BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        question.difficulty,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.warning,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.success
                                            .withValues(alpha: 0.2),
                                        borderRadius:
                                            BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        question.subject,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.2),
                                        borderRadius:
                                            BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        '${question.pointsValue} pts',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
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
                );
              }),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveChallenges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Text(
                          'Simpan Pertanyaan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIndividualTab() {
    final registeredUsers = widget.competition.registeredUsers ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.person,
                  color: AppColors.success,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Peserta Individual: ${registeredUsers.length}/${widget.competition.quota}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (registeredUsers.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 48,
                      color: AppColors.textSecondary.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Belum ada peserta individual',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: List.generate(
                registeredUsers.length,
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    elevation: 1,
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text('${index + 1}'),
                      ),
                      title: Text(
                        registeredUsers[index],
                        style: AppTextStyles.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Peserta #${index + 1}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        color: AppColors.danger,
                        onPressed: () {
                          _showUnregisterDialog(
                            context,
                            registeredUsers[index],
                            true,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGroupsTab() {
    final registeredGroups = widget.competition.registeredGroups ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.group,
                  color: AppColors.success,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Kelompok Terdaftar: ${registeredGroups.length}/${widget.competition.quota}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (registeredGroups.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(
                      Icons.groups_2,
                      size: 48,
                      color: AppColors.textSecondary.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Belum ada kelompok terdaftar',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: List.generate(
                registeredGroups.length,
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    elevation: 1,
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text('${index + 1}'),
                      ),
                      title: Text(
                        registeredGroups[index],
                        style: AppTextStyles.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Kelompok #${index + 1}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        color: AppColors.danger,
                        onPressed: () {
                          _showUnregisterDialog(
                            context,
                            registeredGroups[index],
                            false,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showUnregisterDialog(
    BuildContext context,
    String userId,
    bool isIndividual,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Batalkan Pendaftaran'),
        content: Text(
          'Apakah Anda yakin ingin membatalkan pendaftaran ${isIndividual ? 'peserta' : 'kelompok'} ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _unregister(userId, isIndividual);
            },
            child: const Text(
              'Batalkan',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _unregister(String userId, bool isIndividual) async {
    try {
      final competitionService = CompetitionService();
      final success = isIndividual
          ? await competitionService.unregisterUserFromCompetition(
              competitionId: widget.competition.id,
              userId: userId,
            )
          : await competitionService.unregisterGroupFromCompetition(
              competitionId: widget.competition.id,
              groupId: userId,
            );

      if (mounted) {
        if (success) {
          context.read<CompetitionProvider>().loadCompetitions();
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${isIndividual ? 'Peserta' : 'Kelompok'} berhasil dihapus',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}

class _CompetitionEditSheet extends StatefulWidget {
  final dynamic competition;

  const _CompetitionEditSheet({required this.competition});

  @override
  State<_CompetitionEditSheet> createState() => _CompetitionEditSheetState();
}

class _CompetitionEditSheetState extends State<_CompetitionEditSheet> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _individualQuotaController;
  late TextEditingController _groupQuotaController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.competition.title);
    _descriptionController = TextEditingController(text: widget.competition.description);
    _individualQuotaController = TextEditingController(
      text: widget.competition.individualQuota.toString(),
    );
    _groupQuotaController = TextEditingController(
      text: widget.competition.groupQuota.toString(),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _individualQuotaController.dispose();
    _groupQuotaController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (_titleController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _individualQuotaController.text.isEmpty ||
        _groupQuotaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field wajib diisi')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final competitionService = CompetitionService();
      final updatedCompetition = widget.competition.copyWith(
        title: _titleController.text,
        description: _descriptionController.text,
        individualQuota: int.parse(_individualQuotaController.text),
        groupQuota: int.parse(_groupQuotaController.text),
      );

      final success = await competitionService.updateCompetition(updatedCompetition);
      if (success && mounted) {
        context.read<CompetitionProvider>().loadCompetitions();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kompetisi berhasil diperbarui')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Edit Kompetisi',
            style: AppTextStyles.heading3,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: 'Nama Kompetisi',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descriptionController,
            decoration: InputDecoration(
              labelText: 'Deskripsi',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          Text(
            'Kuota Peserta',
            style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _individualQuotaController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Kuota Per Peserta (Individual)',
              hintText: 'Jumlah peserta individual yang dapat mendaftar',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _groupQuotaController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Kuota Per Kelompok (Group)',
              hintText: 'Jumlah kelompok yang dapat mendaftar',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Icons.people),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveChanges,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Text(
                      'Simpan Perubahan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
