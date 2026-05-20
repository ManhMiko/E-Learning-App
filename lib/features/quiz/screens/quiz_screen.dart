import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/common/loading_state.dart';
import '../models/quiz_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class QuizScreen extends ConsumerStatefulWidget {
  final String lessonId;

  const QuizScreen({super.key, required this.lessonId});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  Quiz? _quiz;
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedAnswer;
  bool _answered = false;
  bool _isLoading = true;
  final List<int> _userAnswers = [];

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('quizzes')
        .where('lessonId', isEqualTo: widget.lessonId)
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      final doc = snapshot.docs.first;
      setState(() {
        _quiz = Quiz.fromFirestore(doc.id, doc.data());
        _isLoading = false;
      });
    } else {
      setState(() {
        _quiz = _createSampleQuiz();
        _isLoading = false;
      });
    }
  }

  Quiz _createSampleQuiz() {
    return Quiz(
      id: 'sample',
      lessonId: widget.lessonId,
      title: 'Kiểm tra kiến thức',
      xpReward: 30,
      passingScore: 70,
      createdAt: DateTime.now(),
      questions: [
        QuizQuestion(
          question: 'Flutter là gì?',
          options: ['Ngôn ngữ lập trình', 'Framework cross-platform', 'Database', 'Hệ điều hành'],
          correctIndex: 1,
          explanation: 'Flutter là framework cross-platform của Google để phát triển ứng dụng di động.',
        ),
        QuizQuestion(
          question: 'Riverpod được sử dụng để làm gì?',
          options: ['Database', 'State management', 'Navigation', 'Authentication'],
          correctIndex: 1,
          explanation: 'Riverpod là một thư viện quản lý state cho Flutter.',
        ),
        QuizQuestion(
          question: 'GoRouter dùng để làm gì?',
          options: ['Animation', 'Navigation/ Routing', 'State management', 'API calls'],
          correctIndex: 1,
          explanation: 'GoRouter là thư viện navigation/routing cho Flutter.',
        ),
      ],
    );
  }

  void _selectAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedAnswer = index;
      _answered = true;
      _userAnswers.add(index);
      if (_quiz!.questions[_currentIndex].correctIndex == index) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _quiz!.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _answered = false;
      });
    } else {
      context.go('/quiz-result/${widget.lessonId}/$_score/${_quiz!.questions.length}', extra: _userAnswers);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: LoadingState());
    if (_quiz == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('Không tìm thấy quiz')));

    final question = _quiz!.questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(_quiz!.title),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                '${_currentIndex + 1}/${_quiz!.questions.length}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (_currentIndex + 1) / _quiz!.questions.length,
            backgroundColor: AppColors.divider,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Câu ${_currentIndex + 1}: ${question.question}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ...List.generate(question.options.length, (index) {
                    final isSelected = _selectedAnswer == index;
                    final isCorrectAnswer = question.correctIndex == index;
                    Color? bgColor;
                    Color? borderColor;
                    if (_answered) {
                      if (isCorrectAnswer) {
                        bgColor = AppColors.success.withValues(alpha: 0.15);
                        borderColor = AppColors.success;
                      } else if (isSelected) {
                        bgColor = AppColors.error.withValues(alpha: 0.15);
                        borderColor = AppColors.error;
                      }
                    }
                    return GestureDetector(
                      onTap: () => _selectAnswer(index),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: bgColor ?? (isSelected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.surface),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: borderColor ?? (isSelected ? AppColors.primary : AppColors.divider),
                            width: isSelected || (_answered && isCorrectAnswer) ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: _answered && isCorrectAnswer
                                    ? AppColors.success
                                    : isSelected
                                        ? AppColors.primary
                                        : AppColors.divider,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: _answered && isCorrectAnswer
                                    ? const Icon(Icons.check, size: 18, color: Colors.white)
                                    : _answered && isSelected && !isCorrectAnswer
                                        ? const Icon(Icons.close, size: 18, color: Colors.white)
                                        : Text(String.fromCharCode(65 + index), style: const TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(question.options[index])),
                          ],
                        ),
                      ),
                    );
                  }),
                  if (_answered && question.explanation != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.lightbulb, color: AppColors.warning, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(question.explanation!, style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
            ),
            child: SafeArea(
              child: AppButton(
                text: _currentIndex < _quiz!.questions.length - 1 ? 'Câu tiếp theo' : 'Xem kết quả',
                onPressed: _answered ? _nextQuestion : null,
                isFullWidth: true,
                size: AppButtonSize.large,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
