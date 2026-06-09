import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/leaderboard_provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/competition_provider.dart';
import '../../services/leaderboard_service.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/challenge_card.dart';
import '../../widgets/leaderboard_card.dart';
import '../challenge/challenges_list_screen.dart';
import '../group/my_groups_screen.dart';
import '../competition/competition_list_screen.dart';
import '../leaderboard/leaderboard_screen.dart';
import '../student/live_quiz_available_screen.dart';
import 'student_profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  final LeaderboardService _leaderboardService = LeaderboardService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  Future<void> _initializeData() async {
    try {
      final authProvider = context.read<AuthProvider>();
      final user = authProvider.currentUser;
      final userId = user?.uid;
      
      if (userId != null && user != null) {
        await _leaderboardService.initializeUserLeaderboard(
          userId: userId,
          userName: user.fullName,
          photoUrl: user.photoUrl,
        ).catchError((e) {
          debugPrint('Error initializing user leaderboard: $e');
        });
        
        if (mounted) {
          context.read<ChallengeProvider>().loadChallenges().catchError((e) {
            debugPrint('Error loading challenges: $e');
          });
          context.read<LeaderboardProvider>().loadIndividualLeaderboard().catchError((e) {
            debugPrint('Error loading leaderboard: $e');
          });
          context.read<GroupProvider>().loadUserGroups(userId).catchError((e) {
            debugPrint('Error loading groups: $e');
          });
          context.read<CompetitionProvider>().loadCompetitions().catchError((e) {
            debugPrint('Error loading competitions: $e');
          });
        }
      }
    } catch (e) {
      debugPrint('Error initializing data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (!authProvider.isLoggedIn) {
          return const Scaffold(
            body: Center(child: Text('Tidak login')),
          );
        }

        if (authProvider.currentUser == null) {
          return const Scaffold(
            body: LoadingWidget(),
          );
        }

        final user = authProvider.currentUser!;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text(''),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  icon: Container(
                    decoration: BoxDecoration(
                      color: AppColors.danger.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.logout,
                      color: AppColors.danger,
                      size: 20,
                    ),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Logout'),
                        content: const Text('Apakah Anda yakin ingin logout?'),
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
                            child: const Text('Logout'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          drawer: _buildSideDrawer(),
          body: IndexedStack(
            index: _selectedIndex,
            children: [
              _buildHomeTab(user),
              const ChallengesListScreen(),
              const CompetitionListScreen(),
              const MyGroupsScreen(),
              const LiveQuizAvailableScreen(),
              const LeaderboardScreen(),
              const StudentProfileScreen(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSideDrawer() {
    final navigationItems = [
      {'icon': Icons.home, 'label': 'Dashboard', 'index': 0},
      {'icon': Icons.quiz, 'label': 'Tantangan', 'index': 1},
      {'icon': Icons.sports_esports, 'label': 'Kompetisi', 'index': 2},
      {'icon': Icons.people, 'label': 'Kelompok', 'index': 3},
      {'icon': Icons.lightbulb, 'label': 'Cerdas Cermat', 'index': 4},
      {'icon': Icons.leaderboard, 'label': 'Leaderboard', 'index': 5},
      {'icon': Icons.person, 'label': 'Profil', 'index': 6},
    ];

    return Drawer(
      width: 280,
      child: Container(
        color: AppColors.surface,
        child: Column(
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
              ),
              padding: const EdgeInsets.fromLTRB(16, 40, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: const Icon(
                      Icons.games,
                      size: 32,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Gamifikasi App',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Menu Navigasi',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 16),
                itemCount: navigationItems.length,
                itemBuilder: (context, index) {
                  final item = navigationItems[index] as Map<String, dynamic>;
                  final isSelected = _selectedIndex == item['index'] as int;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withOpacity(0.15)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary.withOpacity(0.3)
                              : Colors.transparent,
                          width: 1,
                        ),
                      ),
                      child: ListTile(
                        leading: Icon(
                          item['icon'] as IconData,
                          color: isSelected ? AppColors.primary : AppColors.textSecondary,
                          size: 22,
                        ),
                        title: Text(
                          item['label'] as String,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? AppColors.primary : AppColors.textPrimary,
                            fontSize: 14,
                          ),
                        ),
                        selected: isSelected,
                        onTap: () {
                          setState(() {
                            _selectedIndex = item['index'] as int;
                          });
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
                  color: AppColors.danger.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.danger.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: ListTile(
                  leading: Icon(
                    Icons.info_outline,
                    color: AppColors.danger,
                    size: 22,
                  ),
                  title: const Text(
                    'Versi 1.0.0',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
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

  Widget _buildHomeTab(dynamic user) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderCard(user),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 28),
                _buildSectionHeader('Tantangan Terbaru', Icons.quiz_outlined),
                const SizedBox(height: 12),
                _buildLatestChallenges(),
                const SizedBox(height: 28),
                _buildSectionHeader('Top 3 Leaderboard', Icons.trending_up),
                const SizedBox(height: 12),
                _buildTopLeaderboard(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(dynamic user) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(12),
                child: const Icon(
                  Icons.person,
                  size: 28,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat datang',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    Text(
                      user.fullName,
                      style: AppTextStyles.heading3.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Consumer<LeaderboardProvider>(
            builder: (context, leaderboardProvider, _) {
              int userRank = 0;
              final leaderboardEntries = leaderboardProvider.individualLeaderboard;
              
              for (int i = 0; i < leaderboardEntries.length; i++) {
                if (leaderboardEntries[i].entityId == user.uid) {
                  userRank = i + 1;
                  break;
                }
              }

              return Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.star,
                      label: 'Poin',
                      value: user.totalPoints.toString(),
                      backgroundColor: Colors.white.withOpacity(0.15),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.trending_up,
                      label: 'Peringkat',
                      value: '#${userRank > 0 ? userRank : '-'}',
                      backgroundColor: Colors.white.withOpacity(0.15),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatItem(
                      icon: Icons.group,
                      label: 'Kelompok',
                      value: user.groupIds.length.toString(),
                      backgroundColor: Colors.white.withOpacity(0.15),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color backgroundColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: Colors.white,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.8),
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
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(8),
          child: Icon(
            icon,
            size: 20,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.heading3.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLatestChallenges() {
    return Consumer<ChallengeProvider>(
      builder: (context, challengeProvider, _) {
        if (challengeProvider.isLoading) {
          return const LoadingWidget();
        }

        if (challengeProvider.challenges.isEmpty) {
          return const EmptyStateWidget(
            title: 'Tidak Ada Tantangan',
            message: 'Belum ada tantangan yang tersedia saat ini',
            icon: Icons.quiz_outlined,
          );
        }

        final latestChallenges = challengeProvider.challenges.take(3).toList();

        return Column(
          children: List.generate(
            latestChallenges.length,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ChallengeCard(
                challenge: latestChallenges[index],
                onTap: () {
                  // Navigate to challenge detail
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopLeaderboard() {
    return Consumer<LeaderboardProvider>(
      builder: (context, leaderboardProvider, _) {
        if (leaderboardProvider.isLoading) {
          return const LoadingWidget();
        }

        if (leaderboardProvider.individualLeaderboard.isEmpty) {
          return const EmptyStateWidget(
            title: 'Leaderboard Kosong',
            message: 'Belum ada data peringkat',
            icon: Icons.leaderboard_outlined,
          );
        }

        final topThree = leaderboardProvider.individualLeaderboard.take(3).toList();

        return Column(
          children: List.generate(
            topThree.length,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LeaderboardCard(
                entry: topThree[index],
              ),
            ),
          ),
        );
      },
    );
  }
}
