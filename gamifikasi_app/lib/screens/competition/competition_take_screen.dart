import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/competition_model.dart';
import '../../models/question_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/competition_provider.dart';
import '../../providers/question_provider.dart';
import '../../services/ai_analysis_service.dart';
import '../../services/leaderboard_updater_service.dart';
import '../../utils/colors.dart';
import '../../widgets/loading_widget.dart';
import 'competition_result_screen.dart';

class CompetitionTakeScreen extends StatefulWidget {
  final CompetitionModel competition;

  const CompetitionTakeScreen({
    super.key,
    required this.competition,
  });

  @override
  State<CompetitionTakeScreen> createState() => _CompetitionTakeScreenState();
}

class _CompetitionTakeScreenState extends State<CompetitionTakeScreen> {
  late Map<String, String> _selectedAnswers;
  late Map<String, TextEditingController> _essayControllers;
  List<QuestionModel> _questions = [];
  int _currentQuestionIndex = 0;
  bool _isLoading = true;
  bool _isSubmitting = false;
  final AIAnalysisService _aiService = AIAnalysisService();
  final LeaderboardUpdaterService _leaderboardService = LeaderboardUpdaterService();

  @override
  void initState() {
    super.initState();
    _selectedAnswers = {};
    _essayControllers = {};
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final questionProvider = context.read<QuestionProvider>();
      final questions = <QuestionModel>[];

      for (String questionId in widget.competition.questionIds) {
        final question = await questionProvider.getQuestionById(questionId);
        if (question != null) {
          questions.add(question);
          _essayControllers[question.id] = TextEditingController();
        }
      }

      setState(() {
        _questions = questions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading questions: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    for (var controller in _essayControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<int> _calculateScore() async {
    int score = 0;
    for (final question in _questions) {
      if (question.questionType == 'essay') {
        final essayAnswer = _essayControllers[question.id]?.text ?? '';
        if (essayAnswer.isNotEmpty) {
          final aiScore = await _aiService.analyzeAnswer(
            userAnswer: essayAnswer,
            expectedAnswer: question.correctAnswer,
          );
          final points = _aiService.calculatePoints(
            aiScore: aiScore,
            maxPoints: question.pointsValue,
          );
          score += points;
        }
      } else {
        final selected = _selectedAnswers[question.id];
        if (selected == question.correctAnswer) {
          score += question.pointsValue;
        }
      }
    }
    return score;
  }

  Future<double> _calculateAccuracy() async {
    double totalAccuracy = 0.0;
    for (final question in _questions) {
      if (question.questionType == 'essay') {
        final essayAnswer = _essayControllers[question.id]?.text ?? '';
        if (essayAnswer.isNotEmpty) {
          final aiScore = await _aiService.analyzeAnswer(
            userAnswer: essayAnswer,
            expectedAnswer: question.correctAnswer,
          );
          totalAccuracy += aiScore;
        }
      } else {
        final selected = _selectedAnswers[question.id];
        if (selected == question.correctAnswer) {
          totalAccuracy += 1.0;
        }
      }
    }
    return _questions.isEmpty ? 0 : totalAccuracy / _questions.length;
  }

  Future<List<CompetitionQuestionResponse>> _generateResponses() async {
    final responses = <CompetitionQuestionResponse>[];
    for (final question in _questions) {
      late final String selectedAnswer;
      late final bool isCorrect;
      late final int scoreObtained;
      late final double aiScore;

      if (question.questionType == 'essay') {
        selectedAnswer = _essayControllers[question.id]?.text ?? '';
        if (selectedAnswer.isNotEmpty) {
          aiScore = await _aiService.analyzeAnswer(
            userAnswer: selectedAnswer,
            expectedAnswer: question.correctAnswer,
          );
          final points = _aiService.calculatePoints(
            aiScore: aiScore,
            maxPoints: question.pointsValue,
          );
          isCorrect = aiScore >= 0.1;
          scoreObtained = points;
        } else {
          isCorrect = false;
          scoreObtained = 0;
          aiScore = 0.0;
        }
      } else {
        selectedAnswer = _selectedAnswers[question.id] ?? '';
        isCorrect = selectedAnswer == question.correctAnswer;
        scoreObtained = isCorrect ? question.pointsValue : 0;
        aiScore = isCorrect ? 1.0 : 0.0;
      }

      responses.add(
        CompetitionQuestionResponse(
          questionId: question.id,
          selectedAnswer: selectedAnswer,
          isCorrect: isCorrect,
          scoreObtained: scoreObtained,
          aiScore: aiScore,
        ),
      );
    }
    return responses;
  }

  void _submitAnswers() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not found')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final competitionProvider = context.read<CompetitionProvider>();
      
      final responses = await _generateResponses();
      final totalScore = await _calculateScore();
      final accuracy = await _calculateAccuracy();

      final response = CompetitionResponse(
        id: const Uuid().v4(),
        competitionId: widget.competition.id,
        respondentId: user.uid,
        respondentName: user.fullName,
        respondentType: 'individual',
        responses: responses,
        totalScore: totalScore,
        accuracy: accuracy,
        submittedAt: DateTime.now(),
        isCompleted: true,
      );

      final success = await competitionProvider.submitResponse(response);

      if (success && mounted) {
        await _leaderboardService.updateLeaderboardOnSubmission(
          userId: user.uid,
          userName: user.fullName,
          photoUrl: user.photoUrl,
          pointsEarned: totalScore,
          aiScore: accuracy,
          submissionType: 'competition',
        );

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => CompetitionResultScreen(
                competition: widget.competition,
                response: response,
              ),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gagal mengumpulkan jawaban')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Soal Kompetisi'),
          backgroundColor: AppColors.surface,
        ),
        body: const LoadingWidget(),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Soal Kompetisi'),
          backgroundColor: AppColors.surface,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.description_outlined,
                size: 80,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              const Text(
                'Tidak Ada Soal',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Kompetisi ini belum memiliki soal',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final question = _questions[_currentQuestionIndex];
    final isMultipleChoice = question.questionType == 'multiple_choice';

    return Scaffold(
      appBar: AppBar(
        title: Text('${_currentQuestionIndex + 1}/${_questions.length}'),
        backgroundColor: AppColors.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question.questionText,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            if (isMultipleChoice) ...[
              ...question.options.asMap().entries.map((entry) {
                final option = entry.value;
                final isSelected = _selectedAnswers[question.id] == option;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedAnswers[question.id] = option;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.grey.shade300,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        color: isSelected
                            ? AppColors.primaryLight
                            : Colors.white,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.grey.shade400,
                                width: 2,
                              ),
                              color: isSelected
                                  ? AppColors.primary
                                  : Colors.white,
                            ),
                            child: isSelected
                                ? const Center(
                                    child: Icon(
                                      Icons.check,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ] else ...[
              TextField(
                controller: _essayControllers[question.id],
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: 'Jawab soal di sini',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  hintText: 'Tuliskan jawaban Anda...',
                ),
              ),
            ],
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentQuestionIndex > 0)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _currentQuestionIndex--;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: Colors.grey.shade300,
                      ),
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.black),
                      label: const Text(
                        'Sebelumnya',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  )
                else
                  const Spacer(),
                if (_currentQuestionIndex > 0) const SizedBox(width: 12),
                if (_currentQuestionIndex < _questions.length - 1)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _currentQuestionIndex++;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: AppColors.primary,
                      ),
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text(
                        'Selanjutnya',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitAnswers,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: AppColors.success,
                      ),
                      child: _isSubmitting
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
                              'Kumpulkan Jawaban',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
