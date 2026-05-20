import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/ai_quiz_provider.dart';
import '../../course/providers/course_provider.dart';

class AIQuizScreen extends ConsumerStatefulWidget {
  const AIQuizScreen({super.key});

  @override
  ConsumerState<AIQuizScreen> createState() => _AIQuizScreenState();
}

class _AIQuizScreenState extends ConsumerState<AIQuizScreen> {
  final _topicController = TextEditingController();
  String? _selectedCourseId;
  int _questionCount = 5;

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(aiQuizGeneratorProvider);
    final coursesAsync = ref.watch(coursesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Tạo Quiz AI'),
          ],
        ),
      ),
      body: quizState.generatedQuiz != null
          ? _buildQuizResult(context, quizState)
          : _buildGeneratorForm(context, quizState, coursesAsync),
    );
  }

  Widget _buildGeneratorForm(
    BuildContext context,
    AIQuizGeneratorState state,
    AsyncValue coursesAsync,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.quiz, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Quiz thông minh',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'AI sẽ tạo bài quiz phù hợp với nội dung bạn chọn',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Error
          if (state.error != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.error!,
                      style: const TextStyle(color: AppColors.error, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

          // Topic Input
          Text('Chủ đề quiz', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _topicController,
            decoration: InputDecoration(
              hintText: 'VD: Flutter Widget, Dart Async, Firebase Auth...',
              prefixIcon: const Icon(Icons.topic),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Theme.of(context).cardColor,
            ),
          ),
          const SizedBox(height: 20),

          // Course Selection
          Text('Khóa học (tùy chọn)', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          coursesAsync.when(
            data: (courses) => DropdownButtonFormField<String?>(
              value: _selectedCourseId,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.school),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Theme.of(context).cardColor,
              ),
              hint: const Text('Chọn khóa học để tạo quiz từ nội dung'),
              items: [
                DropdownMenuItem<String?>(value: null, child: const Text('Tự do - nhập chủ đề')),
                ...courses.map((c) => DropdownMenuItem<String?>(value: c.id, child: Text(c.title))),
              ],
              onChanged: (value) => setState(() => _selectedCourseId = value),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Lỗi: $e'),
          ),
          const SizedBox(height: 20),

          // Question Count
          Text('Số câu hỏi: $_questionCount', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Slider(
            value: _questionCount.toDouble(),
            min: 3,
            max: 10,
            divisions: 7,
            label: '$_questionCount câu',
            activeColor: AppColors.primary,
            onChanged: (value) => setState(() => _questionCount = value.round()),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('3 câu', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              Text('10 câu', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 32),

          // Generate Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: state.isLoading ? null : _generateQuiz,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
              ),
              child: state.isLoading
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        ),
                        SizedBox(width: 12),
                        Text('AI đang tạo quiz...', style: TextStyle(fontSize: 16)),
                      ],
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.auto_awesome),
                        SizedBox(width: 8),
                        Text('Tạo Quiz với AI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizResult(BuildContext context, AIQuizGeneratorState state) {
    final quiz = state.generatedQuiz!;
    return Column(
      children: [
        // Success Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          color: AppColors.success.withValues(alpha: 0.1),
          child: Column(
            children: [
              const Icon(Icons.check_circle, color: AppColors.success, size: 48),
              const SizedBox(height: 8),
              Text(
                'Quiz đã được tạo!',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: AppColors.success),
              ),
              const SizedBox(height: 4),
              Text(
                '${quiz.questions.length} câu hỏi • ${quiz.passingScore}% để đạt • +${quiz.xpReward} XP',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),

        // Questions Preview
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: quiz.questions.length,
            itemBuilder: (context, index) {
              final q = quiz.questions[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Câu ${index + 1}',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(q.question, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 8),
                      ...List.generate(q.options.length, (i) {
                        final isCorrect = i == q.correctIndex;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isCorrect
                                ? AppColors.success.withValues(alpha: 0.1)
                                : Colors.grey.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isCorrect
                                  ? AppColors.success.withValues(alpha: 0.3)
                                  : Colors.grey.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                '${String.fromCharCode(65 + i)}. ',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isCorrect ? AppColors.success : AppColors.textSecondary,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  q.options[i],
                                  style: TextStyle(
                                    color: isCorrect ? AppColors.success : null,
                                    fontWeight: isCorrect ? FontWeight.w600 : null,
                                  ),
                                ),
                              ),
                              if (isCorrect) const Icon(Icons.check, color: AppColors.success, size: 18),
                            ],
                          ),
                        );
                      }),
                      if (q.explanation != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.info.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.lightbulb, color: AppColors.info, size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  q.explanation!,
                                  style: const TextStyle(fontSize: 12, color: AppColors.info),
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

        // Action Buttons
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => ref.read(aiQuizGeneratorProvider.notifier).clear(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Tạo quiz khác'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to take the quiz
                    context.push('/ai-quiz-take/${Uri.encodeComponent(quiz.title)}');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Làm Quiz', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _generateQuiz() {
    if (_selectedCourseId != null) {
      ref.read(aiQuizGeneratorProvider.notifier).generateQuizFromCourse(_selectedCourseId!);
    } else if (_topicController.text.trim().isNotEmpty) {
      ref.read(aiQuizGeneratorProvider.notifier).generateQuiz(
        topic: _topicController.text.trim(),
        courseTitle: 'Tự chọn',
        questionCount: _questionCount,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập chủ đề hoặc chọn khóa học'),
          backgroundColor: AppColors.warning,
        ),
      );
    }
  }
}
