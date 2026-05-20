import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/ai_exercise_provider.dart';
import '../../../services/ai_exercise_generator_service.dart';

class AIExerciseScreen extends ConsumerStatefulWidget {
  const AIExerciseScreen({super.key});

  @override
  ConsumerState<AIExerciseScreen> createState() => _AIExerciseScreenState();
}

class _AIExerciseScreenState extends ConsumerState<AIExerciseScreen> {
  final _topicController = TextEditingController();
  final _lessonController = TextEditingController();

  @override
  void dispose() {
    _topicController.dispose();
    _lessonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aiExerciseProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: AppColors.secondary),
            SizedBox(width: 8),
            Text('Bài tập AI'),
          ],
        ),
      ),
      body: state.exercises.isEmpty
          ? _buildGeneratorForm(context, state)
          : _buildExerciseList(context, state),
    );
  }

  Widget _buildGeneratorForm(BuildContext context, AIExerciseState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF6B6B), Color(0xFFFF9999)],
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
                  child: const Icon(Icons.edit_note, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Luyện tập thông minh',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'AI tạo bài tập phù hợp với nội dung bạn đang học',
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
                    child: Text(state.error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
                  ),
                ],
              ),
            ),

          // Topic
          Text('Chủ đề / Khóa học', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _topicController,
            decoration: InputDecoration(
              hintText: 'VD: Flutter, Dart, Firebase...',
              prefixIcon: const Icon(Icons.topic),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Theme.of(context).cardColor,
            ),
          ),
          const SizedBox(height: 16),

          // Lesson Title
          Text('Bài học cụ thể (tùy chọn)', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _lessonController,
            decoration: InputDecoration(
              hintText: 'VD: Widget và Layout, Async/Await...',
              prefixIcon: const Icon(Icons.book),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Theme.of(context).cardColor,
            ),
          ),
          const SizedBox(height: 32),

          // Generate Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: state.isLoading ? null : _generate,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
              ),
              child: state.isLoading
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                        SizedBox(width: 12),
                        Text('AI đang tạo bài tập...', style: TextStyle(fontSize: 16)),
                      ],
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.auto_awesome),
                        SizedBox(width: 8),
                        Text('Tạo Bài tập với AI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseList(BuildContext context, AIExerciseState state) {
    return Column(
      children: [
        // Progress Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: AppColors.success.withValues(alpha: 0.1),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.success),
              const SizedBox(width: 8),
              Text(
                '${state.exercises.length} bài tập đã sẵn sàng',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.success),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => ref.read(aiExerciseProvider.notifier).clear(),
                child: const Text('Tạo mới'),
              ),
            ],
          ),
        ),

        // Exercise Progress
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: List.generate(state.exercises.length, (index) {
              final answered = state.userAnswers.containsKey(index);
              final isCurrent = index == state.currentExerciseIndex;
              return Expanded(
                child: GestureDetector(
                  onTap: () => ref.read(aiExerciseProvider.notifier).goToExercise(index),
                  child: Container(
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: answered
                          ? AppColors.success
                          : isCurrent
                              ? AppColors.primary
                              : Colors.grey.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),

        // Exercise Content
        Expanded(
          child: _ExerciseContent(
            exercise: state.exercises[state.currentExerciseIndex],
            index: state.currentExerciseIndex,
            total: state.exercises.length,
            userAnswer: state.userAnswers[state.currentExerciseIndex],
            onAnswer: (answer) {
              ref.read(aiExerciseProvider.notifier).setAnswer(state.currentExerciseIndex, answer);
            },
          ),
        ),

        // Navigation
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              if (state.currentExerciseIndex > 0)
                OutlinedButton.icon(
                  onPressed: () => ref.read(aiExerciseProvider.notifier).previousExercise(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Trước'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                )
              else
                const SizedBox(width: 100),
              const Spacer(),
              Text(
                '${state.currentExerciseIndex + 1} / ${state.exercises.length}',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (state.currentExerciseIndex < state.exercises.length - 1)
                ElevatedButton.icon(
                  onPressed: () => ref.read(aiExerciseProvider.notifier).nextExercise(),
                  icon: const Text('Tiếp'),
                  label: const Icon(Icons.arrow_forward),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                )
              else
                ElevatedButton.icon(
                  onPressed: () => _showResults(context, state),
                  icon: const Icon(Icons.done_all),
                  label: const Text('Xem kết quả'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _generate() {
    if (_topicController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập chủ đề'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    ref.read(aiExerciseProvider.notifier).generateExercises(
      topic: _topicController.text.trim(),
      lessonTitle: _lessonController.text.trim().isEmpty
          ? _topicController.text.trim()
          : _lessonController.text.trim(),
    );
  }

  void _showResults(BuildContext context, AIExerciseState state) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _ExerciseResultsSheet(exercises: state.exercises, answers: state.userAnswers),
    );
  }
}

class _ExerciseContent extends StatefulWidget {
  final AIExercise exercise;
  final int index;
  final int total;
  final dynamic userAnswer;
  final Function(dynamic) onAnswer;

  const _ExerciseContent({
    required this.exercise,
    required this.index,
    required this.total,
    this.userAnswer,
    required this.onAnswer,
  });

  @override
  State<_ExerciseContent> createState() => _ExerciseContentState();
}

class _ExerciseContentState extends State<_ExerciseContent> {
  int? _selectedOption;
  final _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.userAnswer != null) {
      if (widget.exercise.type == 'explain' || widget.exercise.type == 'fill_blank') {
        _textController.text = widget.userAnswer.toString();
      } else {
        _selectedOption = widget.userAnswer as int?;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type badge
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _getTypeLabel(widget.exercise.type),
                  style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
              const Spacer(),
              Text(
                'Bài ${widget.index + 1} / ${widget.total}',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Title
          Text(
            widget.exercise.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          // Instruction
          Text(
            widget.exercise.instruction,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 20),

          // Exercise content based on type
          _buildExerciseInput(),
        ],
      ),
    );
  }

  Widget _buildExerciseInput() {
    switch (widget.exercise.type) {
      case 'fill_blank':
        return _buildFillBlank();
      case 'true_false':
        return _buildTrueFalse();
      case 'explain':
        return _buildExplain();
      case 'match':
        return _buildMatch();
      default:
        return _buildMultipleChoice();
    }
  }

  Widget _buildFillBlank() {
    final data = widget.exercise.data;
    final sentence = data['sentence'] ?? '';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(sentence.replaceAll('___', '___'), style: const TextStyle(fontSize: 16, height: 1.6)),
          const SizedBox(height: 12),
          TextField(
            controller: _textController,
            decoration: InputDecoration(
              hintText: 'Nhập đáp án...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
            ),
            onChanged: (v) => widget.onAnswer(v),
          ),
          if (data['hint'] != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.lightbulb, color: AppColors.warning, size: 14),
                const SizedBox(width: 4),
                Text(
                  'Gợi ý: ${data['hint']}',
                  style: const TextStyle(color: AppColors.warning, fontSize: 12),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTrueFalse() {
    final items = widget.exercise.data['items'] as List? ?? [];
    return Column(
      children: items.asMap().entries.map((entry) {
        final item = entry.value as Map<String, dynamic>;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  item['statement'] ?? '',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Đúng'),
                selected: _selectedOption == entry.key * 2,
                selectedColor: AppColors.success.withValues(alpha: 0.2),
                onSelected: (selected) {
                  if (selected) {
                    setState(() => _selectedOption = entry.key * 2);
                    widget.onAnswer({entry.key: true});
                  }
                },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Sai'),
                selected: _selectedOption == entry.key * 2 + 1,
                selectedColor: AppColors.error.withValues(alpha: 0.2),
                onSelected: (selected) {
                  if (selected) {
                    setState(() => _selectedOption = entry.key * 2 + 1);
                    widget.onAnswer({entry.key: false});
                  }
                },
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildExplain() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.exercise.data['question'] ?? '',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _textController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Viết câu trả lời của bạn...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
            ),
            onChanged: (v) => widget.onAnswer(v),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb, color: AppColors.info, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Gợi ý: ${widget.exercise.data['sampleAnswer'] ?? 'Hãy trả lời dựa trên kiến thức đã học'}',
                    style: const TextStyle(color: AppColors.info, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatch() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: const Text(
        'Tính năng ghép cột đang được phát triển...',
        style: TextStyle(color: AppColors.textSecondary),
      ),
    );
  }

  Widget _buildMultipleChoice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: const Text(
        'Chọn đáp án đúng',
        style: TextStyle(color: AppColors.textSecondary),
      ),
    );
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'fill_blank': return '📝 Điền từ';
      case 'true_false': return '✓ Sai / Đúng';
      case 'explain': return '💡 Giải thích';
      case 'match': return '🔗 Ghép cột';
      default: return '📋 Bài tập';
    }
  }
}

class _ExerciseResultsSheet extends StatelessWidget {
  final List<AIExercise> exercises;
  final Map<int, dynamic> answers;

  const _ExerciseResultsSheet({required this.exercises, required this.answers});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'Kết quả bài tập',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Bạn đã hoàn thành ${exercises.length} bài tập',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.lightbulb, color: AppColors.info),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Hãy kiểm tra đáp án và xem giải thích từ AI để học hỏi thêm!',
                    style: TextStyle(color: AppColors.info, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Đã hiểu! Tiếp tục học', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
