import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../models/quiz_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class QuizReviewScreen extends ConsumerStatefulWidget {
  final String lessonId;
  final int score;
  final int total;
  final List<int> userAnswers;

  const QuizReviewScreen({
    super.key,
    required this.lessonId,
    required this.score,
    required this.total,
    required this.userAnswers,
  });

  @override
  ConsumerState<QuizReviewScreen> createState() => _QuizReviewScreenState();
}

class _QuizReviewScreenState extends ConsumerState<QuizReviewScreen> {
  Quiz? _quiz;
  bool _isLoading = true;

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
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_quiz == null || _quiz!.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Xem lại quiz')),
        body: const Center(child: Text('Không có dữ liệu quiz')),
      );
    }

    final percentage = (widget.score / widget.total * 100).round();
    final isPass = percentage >= 70;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Xem lại bài làm'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.go('/quiz/${widget.lessonId}'),
            tooltip: 'Làm lại',
          ),
        ],
      ),
      body: Column(
        children: [
          // Score header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isPass
                    ? [AppColors.success, AppColors.success.withValues(alpha: 0.7)]
                    : [AppColors.error, AppColors.error.withValues(alpha: 0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                Icon(isPass ? Icons.check_circle : Icons.cancel, size: 64, color: Colors.white),
                const SizedBox(height: 12),
                Text(
                  '$percentage%',
                  style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  '${widget.score}/${widget.total} câu đúng',
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isPass ? 'Đạt yêu cầu' : 'Chưa đạt yêu cầu (cần 70%)',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // Question list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _quiz!.questions.length,
              itemBuilder: (context, index) {
                final question = _quiz!.questions[index];
                final userAnswer = index < widget.userAnswers.length ? widget.userAnswers[index] : null;
                final isCorrect = userAnswer == question.correctIndex;

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isCorrect ? AppColors.success : AppColors.error,
                      width: 2,
                    ),
                  ),
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isCorrect ? AppColors.success.withValues(alpha: 0.1) : AppColors.error.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isCorrect ? Icons.check : Icons.close,
                          color: isCorrect ? AppColors.success : AppColors.error,
                        ),
                      ),
                      title: Text(
                        'Câu ${index + 1}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      subtitle: Text(
                        isCorrect ? 'Đúng' : 'Sai',
                        style: TextStyle(
                          color: isCorrect ? AppColors.success : AppColors.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            question.question,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(question.options.length, (optIndex) {
                          final isSelectedAnswer = userAnswer == optIndex;
                          final isCorrectAnswer = question.correctIndex == optIndex;
                          Color bgColor = Colors.transparent;
                          Color borderColor = AppColors.divider;
                          Color textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;

                          if (isCorrectAnswer) {
                            bgColor = AppColors.success.withValues(alpha: 0.1);
                            borderColor = AppColors.success;
                            textColor = AppColors.success;
                          } else if (isSelectedAnswer) {
                            bgColor = AppColors.error.withValues(alpha: 0.1);
                            borderColor = AppColors.error;
                            textColor = AppColors.error;
                          }

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: isCorrectAnswer ? AppColors.success : isSelectedAnswer ? AppColors.error : AppColors.divider,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      String.fromCharCode(65 + optIndex),
                                      style: TextStyle(
                                        color: (isCorrectAnswer || isSelectedAnswer) ? Colors.white : AppColors.textSecondary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    question.options[optIndex],
                                    style: TextStyle(color: textColor, fontWeight: isCorrectAnswer || isSelectedAnswer ? FontWeight.bold : FontWeight.normal),
                                  ),
                                ),
                                if (isCorrectAnswer) const Icon(Icons.check_circle, color: AppColors.success, size: 20),
                                if (isSelectedAnswer && !isCorrectAnswer) const Icon(Icons.cancel, color: AppColors.error, size: 20),
                              ],
                            ),
                          );
                        }),
                        if (question.explanation != null) ...[
                          const SizedBox(height: 8),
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
                                  child: Text(
                                    question.explanation!,
                                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'Làm lại',
                      onPressed: () => context.go('/quiz/${widget.lessonId}'),
                      variant: AppButtonVariant.outline,
                      icon: Icons.refresh,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      text: 'Tiếp tục',
                      onPressed: () => context.go('/home'),
                      icon: Icons.arrow_forward,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
