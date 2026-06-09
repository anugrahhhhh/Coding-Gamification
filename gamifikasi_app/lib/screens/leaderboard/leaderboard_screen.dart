import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/leaderboard_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/leaderboard_card.dart';
import '../../utils/colors.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({Key? key}) : super(key: key);

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _showGroupLeaderboard = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    Future.microtask(() {
      final leaderboardProvider = context.read<LeaderboardProvider>();
      leaderboardProvider.loadCompetitionLeaderboard();
      leaderboardProvider.loadChallengeLeaderboard();
      leaderboardProvider.loadLiveQuizLeaderboard();
      leaderboardProvider.listenToCompetitionLeaderboard();
      leaderboardProvider.listenToChallengeLeaderboard();
      leaderboardProvider.listenToLiveQuizLeaderboard();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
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
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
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
                      padding: const EdgeInsets.all(10),
                      child: const Icon(
                        Icons.leaderboard_outlined,
                        size: 24,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Leaderboard',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.all(4),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _showGroupLeaderboard = false;
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: !_showGroupLeaderboard
                                        ? Colors.white.withOpacity(0.25)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Individu',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: !_showGroupLeaderboard
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _showGroupLeaderboard = true;
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _showGroupLeaderboard
                                        ? Colors.white.withOpacity(0.25)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Kelompok',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: _showGroupLeaderboard
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TabBar(
                  controller: _tabController,
                  indicatorColor: Colors.white,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white.withOpacity(0.6),
                  tabs: const [
                    Tab(text: 'Kompetisi'),
                    Tab(text: 'Tantangan'),
                    Tab(text: 'Cerdas Cermat'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCompetitionLeaderboard(),
                _buildChallengeLeaderboard(),
                _buildLiveQuizLeaderboard(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompetitionLeaderboard() {
    return Consumer<LeaderboardProvider>(
      builder: (context, leaderboardProvider, _) {
        if (leaderboardProvider.isLoading) {
          return const LoadingWidget();
        }

        final leaderboard = _showGroupLeaderboard
            ? leaderboardProvider.competitionLeaderboard
                .where((lb) => lb.entityType == 'group')
                .toList()
            : leaderboardProvider.competitionLeaderboard
                .where((lb) => lb.entityType == 'user' || lb.entityType.isEmpty)
                .toList();

        if (leaderboard.isEmpty) {
          return EmptyStateWidget(
            title: 'Leaderboard Kosong',
            message: _showGroupLeaderboard
                ? 'Belum ada data peringkat kompetisi kelompok'
                : 'Belum ada data peringkat kompetisi individu',
            icon: Icons.leaderboard_outlined,
          );
        }

        final topThree = leaderboard.take(3).toList();
        final remaining = leaderboard.skip(3).toList();

        return SingleChildScrollView(
          child: Column(
            children: [
              if (topThree.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      if (topThree.length >= 2)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (topThree.length > 1)
                              _buildTopThreePodium(topThree[1], 2),
                            if (topThree.length > 0)
                              _buildTopThreePodium(topThree[0], 1),
                            if (topThree.length > 2)
                              _buildTopThreePodium(topThree[2], 3),
                          ],
                        )
                      else if (topThree.length == 1)
                        _buildTopThreePodium(topThree[0], 1),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
              if (remaining.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Peringkat 4 ke bawah',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: remaining.length,
                  itemBuilder: (context, index) {
                    final entry = remaining[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: LeaderboardCard(
                        entry: entry,
                        isHighlighted: false,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopThreePodium(
      dynamic entry, int rank) {
    final medalEmoji = rank == 1 ? '🥇' : rank == 2 ? '🥈' : '🥉';
    final medalColor = rank == 1
        ? const Color(0xFFFFD700)
        : rank == 2
            ? const Color(0xFFC0C0C0)
            : const Color(0xFFCD7F32);
    final podiumHeight = rank == 1 ? 200.0 : rank == 2 ? 160.0 : 120.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          color: AppColors.primaryLight,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  medalEmoji,
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 70,
                  child: Text(
                    entry.entityName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      overflow: TextOverflow.ellipsis,
                    ),
                    maxLines: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${entry.totalPoints} poin',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 80,
          height: podiumHeight,
          decoration: BoxDecoration(
            color: medalColor.withValues(alpha: 0.3),
            border: Border.all(color: medalColor, width: 2),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            '$rank',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: medalColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChallengeLeaderboard() {
    return Consumer<LeaderboardProvider>(
      builder: (context, leaderboardProvider, _) {
        if (leaderboardProvider.isLoading) {
          return const LoadingWidget();
        }

        final leaderboard = _showGroupLeaderboard
            ? leaderboardProvider.challengeLeaderboard
                .where((lb) => lb.entityType == 'group')
                .toList()
            : leaderboardProvider.challengeLeaderboard
                .where((lb) => lb.entityType == 'user' || lb.entityType.isEmpty)
                .toList();

        if (leaderboard.isEmpty) {
          return EmptyStateWidget(
            title: 'Leaderboard Kosong',
            message: _showGroupLeaderboard
                ? 'Belum ada data peringkat tantangan kelompok'
                : 'Belum ada data peringkat tantangan individu',
            icon: Icons.leaderboard_outlined,
          );
        }

        final topThree = leaderboard.take(3).toList();
        final remaining = leaderboard.skip(3).toList();

        return SingleChildScrollView(
          child: Column(
            children: [
              if (topThree.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      if (topThree.length >= 2)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (topThree.length > 1)
                              _buildTopThreePodium(topThree[1], 2),
                            if (topThree.length > 0)
                              _buildTopThreePodium(topThree[0], 1),
                            if (topThree.length > 2)
                              _buildTopThreePodium(topThree[2], 3),
                          ],
                        )
                      else if (topThree.length == 1)
                        _buildTopThreePodium(topThree[0], 1),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
              if (remaining.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Peringkat 4 ke bawah',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: remaining.length,
                  itemBuilder: (context, index) {
                    final entry = remaining[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: LeaderboardCard(
                        entry: entry,
                        isHighlighted: false,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildLiveQuizLeaderboard() {
    return Consumer<LeaderboardProvider>(
      builder: (context, leaderboardProvider, _) {
        if (leaderboardProvider.isLoading) {
          return const LoadingWidget();
        }

        final leaderboard = _showGroupLeaderboard
            ? leaderboardProvider.liveQuizLeaderboard
                .where((lb) => lb.entityType == 'group')
                .toList()
            : leaderboardProvider.liveQuizLeaderboard
                .where((lb) => lb.entityType == 'user' || lb.entityType.isEmpty)
                .toList();

        if (leaderboard.isEmpty) {
          return EmptyStateWidget(
            title: 'Leaderboard Kosong',
            message: _showGroupLeaderboard
                ? 'Belum ada data peringkat cerdas cermat kelompok'
                : 'Belum ada data peringkat cerdas cermat individu',
            icon: Icons.leaderboard_outlined,
          );
        }

        final topThree = leaderboard.take(3).toList();
        final remaining = leaderboard.skip(3).toList();

        return SingleChildScrollView(
          child: Column(
            children: [
              if (topThree.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      if (topThree.length >= 2)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (topThree.length > 1)
                              _buildTopThreePodium(topThree[1], 2),
                            if (topThree.length > 0)
                              _buildTopThreePodium(topThree[0], 1),
                            if (topThree.length > 2)
                              _buildTopThreePodium(topThree[2], 3),
                          ],
                        )
                      else if (topThree.length == 1)
                        _buildTopThreePodium(topThree[0], 1),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
              if (remaining.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Peringkat 4 ke bawah',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: remaining.length,
                  itemBuilder: (context, index) {
                    final entry = remaining[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: LeaderboardCard(
                        entry: entry,
                        isHighlighted: false,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        );
      },
    );
  }
}
