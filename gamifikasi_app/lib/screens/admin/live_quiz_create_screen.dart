import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/live_quiz_model.dart';
import '../../providers/live_quiz_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import 'package:uuid/uuid.dart';

class LiveQuizCreateScreen extends StatefulWidget {
  final LiveQuizModel? quiz;

  const LiveQuizCreateScreen({
    super.key,
    this.quiz,
  });

  @override
  State<LiveQuizCreateScreen> createState() => _LiveQuizCreateScreenState();
}

class _LiveQuizCreateScreenState extends State<LiveQuizCreateScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _durationController;
  late TextEditingController _points;
  late DateTime _startTime;
  late DateTime _endTime;
  int _durationMinutes = 30;
  int _totalPoints = 100;
  bool _allowIndividual = true;
  bool _allowGroup = true;
  final String _quizType = 'multiple_choice';
  List<LiveQuizQuestion> _questions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.quiz?.title ?? '');
    _descriptionController = TextEditingController(text: widget.quiz?.description ?? '');
    _startTime = widget.quiz?.startTime ?? DateTime.now().add(const Duration(hours: 1));
    _durationMinutes = widget.quiz?.durationMinutes ?? 30;
    _endTime = _startTime.add(Duration(minutes: _durationMinutes));
    _totalPoints = widget.quiz?.totalPoints ?? 100;
    _durationController = TextEditingController(text: _durationMinutes.toString());
    _points = TextEditingController(text: _totalPoints.toString());
    _allowIndividual = widget.quiz?.allowIndividualParticipation ?? true;
    _allowGroup = widget.quiz?.allowGroupParticipation ?? true;
    _questions = List.from(widget.quiz?.questions ?? []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _points.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isStart ? _startTime : _endTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(isStart ? _startTime : _endTime),
      );

      if (time != null && mounted) {
        setState(() {
          final dateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );

          if (isStart) {
            _startTime = dateTime;
            _endTime = _startTime.add(Duration(minutes: _durationMinutes));
          }
        });
      }
    }
  }

  void _addQuestion() {
    showDialog(
      context: context,
      builder: (context) => _QuestionEditDialog(
        question: null,
        onSave: (question) {
          setState(() {
            _questions.add(question);
          });
        },
      ),
    );
  }

  void _editQuestion(int index) {
    showDialog(
      context: context,
      builder: (context) => _QuestionEditDialog(
        question: _questions[index],
        onSave: (question) {
          setState(() {
            _questions[index] = question;
          });
        },
      ),
    );
  }

  void _deleteQuestion(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Soal'),
        content: const Text('Apakah Anda yakin ingin menghapus soal ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _questions.removeAt(index);
              });
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _saveQuiz() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul quiz tidak boleh kosong')),
      );
      return;
    }

    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal tambahkan 1 soal')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final liveQuizProvider = context.read<LiveQuizProvider>();

      final calculatedEndTime = _startTime.add(Duration(minutes: _durationMinutes));
      
      final quiz = LiveQuizModel(
        id: widget.quiz?.id ?? const Uuid().v4(),
        title: _titleController.text,
        description: _descriptionController.text,
        createdBy: authProvider.currentUser?.uid ?? '',
        createdAt: widget.quiz?.createdAt ?? DateTime.now(),
        startTime: _startTime,
        endTime: calculatedEndTime,
        durationMinutes: _durationMinutes,
        questions: _questions,
        isActive: widget.quiz?.isActive ?? false,
        isPublished: widget.quiz?.isPublished ?? false,
        quizType: _quizType,
        totalPoints: _totalPoints,
        allowGroupParticipation: _allowGroup,
        allowIndividualParticipation: _allowIndividual,
        classIds: widget.quiz?.classIds ?? [],
      );

      bool success;
      if (widget.quiz != null) {
        success = await liveQuizProvider.updateLiveQuiz(quiz);
      } else {
        success = await liveQuizProvider.createLiveQuiz(quiz);
      }

      if (success && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.quiz != null
                  ? 'Quiz berhasil diperbarui'
                  : 'Quiz berhasil dibuat',
            ),
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(widget.quiz != null ? 'Edit Quiz' : 'Buat Quiz Baru'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBasicInfoSection(),
            const SizedBox(height: 28),
            _buildTimingSection(),
            const SizedBox(height: 28),
            _buildSettingsSection(),
            const SizedBox(height: 28),
            _buildQuestionsSection(),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveQuiz,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Text(widget.quiz != null ? 'Simpan Perubahan' : 'Buat Quiz'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(8),
              child: Icon(
                Icons.info_outline,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Informasi Dasar',
              style: AppTextStyles.heading3.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _titleController,
          decoration: InputDecoration(
            hintText: 'Judul Quiz',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            filled: true,
            fillColor: AppColors.surface,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _descriptionController,
          decoration: InputDecoration(
            hintText: 'Deskripsi Quiz (Opsional)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            filled: true,
            fillColor: AppColors.surface,
          ),
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildTimingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(8),
              child: Icon(
                Icons.schedule,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Waktu Quiz',
              style: AppTextStyles.heading3.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ListTile(
          title: const Text('Mulai'),
          subtitle: Text(
            '${_startTime.day}/${_startTime.month}/${_startTime.year} ${_startTime.hour}:${_startTime.minute.toString().padLeft(2, '0')}',
          ),
          trailing: const Icon(Icons.edit),
          onTap: () => _selectDateTime(true),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: AppColors.border),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selesai',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_endTime.day}/${_endTime.month}/${_endTime.year} ${_endTime.hour}:${_endTime.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Icon(Icons.lock, size: 16, color: AppColors.textSecondary),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Dikalkulasi otomatis dari waktu mulai + durasi',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _durationController,
          onChanged: (value) {
            setState(() {
              _durationMinutes = int.tryParse(value) ?? 30;
              _endTime = _startTime.add(Duration(minutes: _durationMinutes));
            });
          },
          decoration: InputDecoration(
            labelText: 'Durasi (menit)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            filled: true,
            fillColor: AppColors.surface,
          ),
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildSettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(8),
              child: Icon(
                Icons.settings,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Pengaturan',
              style: AppTextStyles.heading3.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _points,
          onChanged: (value) {
            setState(() {
              _totalPoints = int.tryParse(value) ?? 100;
            });
          },
          decoration: InputDecoration(
            labelText: 'Total Poin',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            filled: true,
            fillColor: AppColors.surface,
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        CheckboxListTile(
          title: const Text('Izinkan Partisipasi Individual'),
          value: _allowIndividual,
          onChanged: (value) {
            setState(() {
              _allowIndividual = value ?? true;
            });
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        CheckboxListTile(
          title: const Text('Izinkan Partisipasi Kelompok'),
          value: _allowGroup,
          onChanged: (value) {
            setState(() {
              _allowGroup = value ?? true;
            });
          },
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.help_outline,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Soal (${_questions.length})',
                  style: AppTextStyles.heading3.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _addQuestion,
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_questions.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.help_outline,
                    size: 48,
                    color: AppColors.textSecondary.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada soal',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _questions.length,
            itemBuilder: (context, index) {
              final question = _questions[index];
              final isEssay = question.questionType == 'essay';
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Soal ${index + 1}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 18),
                                  onPressed: () => _editQuestion(index),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      size: 18, color: Colors.red),
                                  onPressed: () =>
                                      _deleteQuestion(index),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          question.question,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isEssay
                                    ? AppColors.warning.withValues(alpha: 0.1)
                                    : AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isEssay ? 'Esai' : '${question.options.length} Pilihan',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isEssay ? AppColors.warning : AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${question.points} Poin',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w500,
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
    );
  }
}

class _QuestionEditDialog extends StatefulWidget {
  final LiveQuizQuestion? question;
  final Function(LiveQuizQuestion) onSave;

  const _QuestionEditDialog({
    super.key,
    required this.question,
    required this.onSave,
  });

  @override
  State<_QuestionEditDialog> createState() => _QuestionEditDialogState();
}

class _QuestionEditDialogState extends State<_QuestionEditDialog> {
  late TextEditingController _questionController;
  late TextEditingController _explanationController;
  late TextEditingController _pointsEditingController;
  late TextEditingController _correctAnswerController;
  late List<TextEditingController> _optionControllers;
  late int _points;
  late String _correctAnswer;
  late String _questionType;

  @override
  void initState() {
    super.initState();
    _questionController = TextEditingController(
      text: widget.question?.question ?? '',
    );
    _explanationController = TextEditingController(
      text: widget.question?.explanation ?? '',
    );
    _points = widget.question?.points ?? 10;
    _pointsEditingController = TextEditingController(
      text: _points.toString(),
    );
    _questionType = widget.question?.questionType ?? 'multiple_choice';
    _optionControllers = (widget.question?.options ?? ['', '', '', ''])
        .map((opt) => TextEditingController(text: opt))
        .toList();
    _correctAnswer = widget.question?.correctAnswer ?? '';
    _correctAnswerController = TextEditingController(
      text: _correctAnswer,
    );
  }

  @override
  void dispose() {
    _questionController.dispose();
    _explanationController.dispose();
    _pointsEditingController.dispose();
    _correctAnswerController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.question != null ? 'Edit Soal' : 'Tambah Soal',
              style: AppTextStyles.heading3.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tipe Soal',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _questionType = 'multiple_choice';
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _questionType == 'multiple_choice'
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : Colors.transparent,
                      side: BorderSide(
                        color: _questionType == 'multiple_choice'
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                    ),
                    child: Text(
                      'Pilihan Ganda',
                      style: TextStyle(
                        color: _questionType == 'multiple_choice'
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _questionType = 'essay';
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _questionType == 'essay'
                          ? AppColors.warning.withValues(alpha: 0.1)
                          : Colors.transparent,
                      side: BorderSide(
                        color: _questionType == 'essay'
                            ? AppColors.warning
                            : AppColors.border,
                      ),
                    ),
                    child: Text(
                      'Esai',
                      style: TextStyle(
                        color: _questionType == 'essay'
                            ? AppColors.warning
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _questionController,
              decoration: InputDecoration(
                labelText: 'Pertanyaan',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pointsEditingController,
              onChanged: (value) {
                _points = int.tryParse(value) ?? 10;
              },
              decoration: InputDecoration(
                labelText: 'Poin',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            if (_questionType == 'multiple_choice') ...[
              Text(
                'Pilihan Jawaban',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _optionControllers.length,
                itemBuilder: (context, index) {
                  final char = String.fromCharCode(65 + index);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _correctAnswer == _optionControllers[index].text,
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                _correctAnswer = _optionControllers[index].text;
                                _correctAnswerController.text = _correctAnswer;
                              }
                            });
                          },
                        ),
                        Expanded(
                          child: TextField(
                            controller: _optionControllers[index],
                            onChanged: (_) {
                              setState(() {});
                            },
                            decoration: InputDecoration(
                              prefixText: '$char. ',
                              hintText: 'Pilihan jawaban',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ] else ...[
              Text(
                'Jawaban/Model Jawaban',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _correctAnswerController,
                onChanged: (value) {
                  _correctAnswer = value;
                },
                decoration: InputDecoration(
                  labelText: 'Jawaban Model/Kunci Jawaban',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  hintText: 'Masukkan jawaban model atau kunci jawaban',
                ),
                maxLines: 3,
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _explanationController,
              decoration: InputDecoration(
                labelText: 'Penjelasan (Opsional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.textSecondary,
                  ),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_questionController.text.isEmpty ||
                        _correctAnswer.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Lengkapi semua field yang wajib'),
                        ),
                      );
                      return;
                    }

                    final options = _questionType == 'multiple_choice'
                        ? (_optionControllers
                            .map((c) => c.text)
                            .where((text) => text.isNotEmpty)
                            .toList() as List<String>)
                        : <String>[];

                    final question = LiveQuizQuestion(
                      id: widget.question?.id ?? const Uuid().v4(),
                      question: _questionController.text,
                      questionType: _questionType,
                      options: options,
                      correctAnswer: _correctAnswer,
                      points: _points,
                      explanation: _explanationController.text.isEmpty
                          ? null
                          : _explanationController.text,
                    );

                    widget.onSave(question);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child: const Text('Simpan'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
