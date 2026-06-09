import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/live_quiz_model.dart';
import '../../providers/live_quiz_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../services/ai_analysis_service.dart';
import 'live_quiz_result_screen.dart';

class LiveQuizTakeScreen extends StatefulWidget {
  final LiveQuizModel quiz;
  final String participationType;
  final String? groupId;
  final String userId;
  final String userName;

  const LiveQuizTakeScreen({
    Key? key,
    required this.quiz,
    required this.participationType,
    this.groupId,
    required this.userId,
    required this.userName,
  }) : super(key: key);

  @override
  State<LiveQuizTakeScreen> createState() => _LiveQuizTakeScreenState();
}

class _LiveQuizTakeScreenState extends State<LiveQuizTakeScreen> {
  late Map<String, String> _selectedAnswers;
  late Map<String, TextEditingController> _essayControllers;
  int _currentQuestionIndex = 0;
  late DateTime _startTime;
  bool _isSubmitting = false;
  final AIAnalysisService _aiService = AIAnalysisService();

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _selectedAnswers = {};
    _essayControllers = {};
    for (var question in widget.quiz.questions) {
      _essayControllers[question.id] = TextEditingController();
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
    for (int i = 0; i < widget.quiz.questions.length; i++) {
      final question = widget.quiz.questions[i];
      if (question.questionType == 'essay') {
        final essayAnswer = _essayControllers[question.id]?.text ?? '';
        if (essayAnswer.isNotEmpty) {
          final aiScore = await _aiService.analyzeAnswer(
            userAnswer: essayAnswer,
            expectedAnswer: question.correctAnswer,
          );
          final points = _aiService.calculatePoints(
            aiScore: aiScore,
            maxPoints: question.points,
          );
          score += points;
        }
      } else {
        final selected = _selectedAnswers[question.id];
        if (selected == question.correctAnswer) {
          score += question.points;
        }
      }
    }
    return score;
  }

  Future<double> _calculateAccuracy() async {
    double totalAccuracy = 0.0;
    for (final question in widget.quiz.questions) {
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
    return widget.quiz.questions.isEmpty ? 0 : totalAccuracy / widget.quiz.questions.length;
  }

  Future<List<QuestionResponse>> _generateResponses() async {
    final responses = <QuestionResponse>[];
    for (final question in widget.quiz.questions) {
      late final String selectedAnswer;
      late final bool isCorrect;
      late final int scoreObtained;

      if (question.questionType == 'essay') {
        selectedAnswer = _essayControllers[question.id]?.text ?? '';
        if (selectedAnswer.isNotEmpty) {
          final aiScore = await _aiService.analyzeAnswer(
            userAnswer: selectedAnswer,
            expectedAnswer: question.correctAnswer,
          );
          final points = _aiService.calculatePoints(
            aiScore: aiScore,
            maxPoints: question.points,
          );
          isCorrect = aiScore >= 0.1;
          scoreObtained = points;
        } else {
          isCorrect = false;
          scoreObtained = 0;
        }
      } else {
        selectedAnswer = _selectedAnswers[question.id] ?? '';
        isCorrect = selectedAnswer == question.correctAnswer;
        scoreObtained = isCorrect ? question.points : 0;
      }

      responses.add(
        QuestionResponse(
          questionId: question.id,
          selectedAnswer: selectedAnswer,
          isCorrect: isCorrect,
          scoreObtained: scoreObtained,
          timeSpentSeconds: 0,
        ),
      );
    }
    return responses;
  }

  Future<void> _submitQuiz() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Pengumpulan'),
        content: const Text('Apakah Anda yakin ingin mengumpulkan jawaban?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Lanjut Mengerjakan'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Kumpulkan'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSubmitting = true);

    try {
      final responses = await _generateResponses();
      final totalScore = await _calculateScore();
      final accuracy = await _calculateAccuracy();
      final endTime = DateTime.now();

      final response = LiveQuizResponse(
        id: '',
        quizId: widget.quiz.id,
        respondentId: widget.participationType == 'individual'
            ? widget.userId
            : (widget.groupId ?? widget.userId),
        respondentName: widget.participationType == 'individual'
            ? widget.userName
            : 'Grup',
        respondentType: widget.participationType,
        groupId: widget.groupId,
        responses: responses,
        totalScore: totalScore,
        accuracy: accuracy,
        startTime: _startTime,
        endTime: endTime,
        timeSpentSeconds: endTime.difference(_startTime).inSeconds,
        isCompleted: true,
      );

      final liveQuizProvider = context.read<LiveQuizProvider>();
      final success = await liveQuizProvider.submitResponse(response);

      if (success && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => LiveQuizResultScreen(
              quiz: widget.quiz,
              response: response,
            ),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengumpulkan jawaban')),
        );
      }
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.quiz.questions.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 80,
                color: AppColors.danger,
              ),
              const SizedBox(height: 16),
              Text(
                'Quiz tidak memiliki soal',
                style: AppTextStyles.heading3,
              ),
            ],
          ),
        ),
      );
    }

    final currentQuestion = widget.quiz.questions[_currentQuestionIndex];
    final timeRemaining =
        widget.quiz.endTime.difference(DateTime.now()).inSeconds;
    final isTimeUp = timeRemaining <= 0;

    if (isTimeUp) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _submitQuiz();
      });
    }

    return WillPopScope(
      onWillPop: () async {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Keluar Quiz'),
            content: const Text('Jawaban Anda akan hilang. Lanjutkan?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Keluar'),
              ),
            ],
          ),
        );
        return proceed ?? false;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(widget.quiz.title),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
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
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Soal ${_currentQuestionIndex + 1}/${widget.quiz.questions.length}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: (_currentQuestionIndex + 1) /
                                  widget.quiz.questions.length,
                              backgroundColor: Colors.white.withOpacity(0.2),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Sisa Waktu',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              isTimeUp
                                  ? '00:00'
                                  : '${(timeRemaining ~/ 60).toString().padLeft(2, '0')}:${(timeRemaining % 60).toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentQuestion.question,
                      style: AppTextStyles.heading3.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (currentQuestion.questionType == 'essay') ...[
                      Text(
                        'Jawaban Esai',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _essayControllers[currentQuestion.id],
                        decoration: InputDecoration(
                          hintText: 'Tulis jawaban Anda di sini...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.all(16),
                        ),
                        maxLines: 6,
                      ),
                    ] else ...[
                      Text(
                        'Pilih Jawaban',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Column(
                        children: List.generate(
                          currentQuestion.options.length,
                          (index) {
                            final option = currentQuestion.options[index];
                            final isSelected =
                                _selectedAnswers[currentQuestion.id] == option;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: isSelected ? 2 : 1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  color: isSelected
                                      ? AppColors.primary.withOpacity(0.1)
                                      : Colors.transparent,
                                ),
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selectedAnswers[currentQuestion.id] =
                                          option;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : AppColors.border,
                                              width: 2,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: isSelected
                                              ? Center(
                                                  child: Container(
                                                    width: 12,
                                                    height: 12,
                                                    decoration: BoxDecoration(
                                                      color: AppColors.primary,
                                                      borderRadius:
                                                          BorderRadius.circular(2),
                                                    ),
                                                  ),
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Text(
                                            option,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentQuestionIndex > 0)
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _currentQuestionIndex--;
                        });
                      },
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Sebelumnya'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.textSecondary,
                      ),
                    ),
                  const Spacer(),
                  if (_currentQuestionIndex < widget.quiz.questions.length - 1)
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _currentQuestionIndex++;
                        });
                      },
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Selanjutnya'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submitQuiz,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation(Colors.white),
                              ),
                            )
                          : const Icon(Icons.check),
                      label: const Text('Kumpulkan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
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
