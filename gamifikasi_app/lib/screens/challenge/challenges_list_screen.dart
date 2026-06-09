import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/challenge_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/challenge_card.dart';
import 'challenge_detail_screen.dart';

class ChallengesListScreen extends StatefulWidget {
  const ChallengesListScreen({Key? key}) : super(key: key);

  @override
  State<ChallengesListScreen> createState() => _ChallengesListScreenState();
}

class _ChallengesListScreenState extends State<ChallengesListScreen> {
  String? _selectedDifficulty;
  String? _selectedLanguage;
  late TextEditingController _searchController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    Future.microtask(
      () => context.read<ChallengeProvider>().loadChallenges(),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<dynamic> _getFilteredChallenges(List<dynamic> challenges) {
    return challenges.where((challenge) {
      final matchSearch = _searchQuery.isEmpty ||
          challenge.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          challenge.description
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
      return matchSearch;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      _selectedDifficulty = null;
      _selectedLanguage = null;
      _searchController.clear();
      _searchQuery = '';
    });
    context.read<ChallengeProvider>().loadChallenges();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<ChallengeProvider>(
        builder: (context, challengeProvider, _) {
          final filteredChallenges = _getFilteredChallenges(challengeProvider.challenges);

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
                            Icons.quiz_outlined,
                            size: 24,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Daftar Tantangan',
                          style: AppTextStyles.heading2.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari tantangan...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: DropdownButton<String>(
                              value: _selectedDifficulty,
                              isExpanded: false,
                              hint: const Text('Kesulitan', style: TextStyle(color: Colors.white)),
                              underline: const SizedBox(),
                              dropdownColor: AppColors.surface,
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('Semua Kesulitan'),
                                ),
                                ...['easy', 'medium', 'hard', 'expert'].map((difficulty) {
                                  String label = difficulty == 'easy'
                                      ? 'Mudah'
                                      : difficulty == 'medium'
                                          ? 'Sedang'
                                          : difficulty == 'hard'
                                              ? 'Sulit'
                                              : 'Expert';
                                  return DropdownMenuItem(
                                    value: difficulty,
                                    child: Text(label),
                                  );
                                }).toList(),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedDifficulty = value;
                                });
                                if (value != null) {
                                  context
                                      .read<ChallengeProvider>()
                                      .loadChallenges(difficulty: value);
                                } else {
                                  context.read<ChallengeProvider>().loadChallenges();
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: DropdownButton<String>(
                              value: _selectedLanguage,
                              isExpanded: false,
                              hint: const Text('Mata Pelajaran', style: TextStyle(color: Colors.white)),
                              underline: const SizedBox(),
                              dropdownColor: AppColors.surface,
                              items: [
                                const DropdownMenuItem(
                                  value: null,
                                  child: Text('Semua Mata Pelajaran'),
                                ),
                                const DropdownMenuItem(
                                  value: 'fisika',
                                  child: Text('Fisika'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedLanguage = value;
                                });
                                if (value != null) {
                                  context
                                      .read<ChallengeProvider>()
                                      .loadChallenges(language: value);
                                } else {
                                  context.read<ChallengeProvider>().loadChallenges();
                                }
                              },
                            ),
                          ),
                          if (_selectedDifficulty != null ||
                              _selectedLanguage != null ||
                              _searchQuery.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.clear_all, color: Colors.white),
                                onPressed: _clearFilters,
                                tooltip: 'Hapus Filter',
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: challengeProvider.isLoading
                    ? const LoadingWidget()
                    : filteredChallenges.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.quiz_outlined,
                                  size: 80,
                                  color: AppColors.textSecondary
                                      .withValues(alpha: 0.3),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Tidak Ada Tantangan',
                                  style: AppTextStyles.heading3,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Belum ada tantangan yang sesuai dengan filter',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filteredChallenges.length,
                            itemBuilder: (context, index) {
                              final challenge = filteredChallenges[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: ChallengeCard(
                                  challenge: challenge,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ChallengeDetailScreen(
                                          challenge: challenge,
                                        ),
                                      ),
                                    );
                                  },
                                ),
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
}
