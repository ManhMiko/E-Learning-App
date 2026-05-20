import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/ai_study_plan_provider.dart';
import '../../../services/ai_study_plan_service.dart';

class AIStudyPlanScreen extends ConsumerStatefulWidget {
  const AIStudyPlanScreen({super.key});

  @override
  ConsumerState<AIStudyPlanScreen> createState() => _AIStudyPlanScreenState();
}

class _AIStudyPlanScreenState extends ConsumerState<AIStudyPlanScreen> {
  int _selectedDays = 7;
  int _selectedMinutes = 60;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _generatePlan();
    });
  }

  void _generatePlan() {
    final user = ref.read(currentUserProvider);
    if (user != null) {
      ref.read(aiStudyPlanProvider.notifier).generateStudyPlan(
        oderId: user.id,
        userName: user.displayName,
        planDays: _selectedDays,
        minutesPerDay: _selectedMinutes,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aiStudyPlanProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: AppColors.success),
            SizedBox(width: 8),
            Text('Lộ trình học AI'),
          ],
        ),
        actions: [
          if (state.planDays.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _generatePlan,
              tooltip: 'Tạo lại lộ trình',
            ),
        ],
      ),
      body: state.isLoading
          ? _buildLoading()
          : state.error != null
              ? _buildError(state.error!)
              : state.planDays.isEmpty
                  ? _buildGeneratorForm()
                  : _buildPlanView(state),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_graph, color: AppColors.success, size: 48),
          ),
          const SizedBox(height: 24),
          Text(
            'AI đang phân tích...',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Đang tạo lộ trình học cá nhân hóa cho bạn',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 200,
            child: LinearProgressIndicator(
              backgroundColor: AppColors.success.withValues(alpha: 0.2),
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 64),
            const SizedBox(height: 16),
            Text(
              'Đã xảy ra lỗi',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: const TextStyle(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _generatePlan,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGeneratorForm() {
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
                colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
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
                  child: const Icon(Icons.route, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Lộ trình cá nhân hóa',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'AI phân tích tiến độ và tạo kế hoạch phù hợp với bạn',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Days
          Text('Số ngày kế hoạch', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Slider(
            value: _selectedDays.toDouble(),
            min: 3,
            max: 14,
            divisions: 11,
            label: '$_selectedDays ngày',
            activeColor: AppColors.success,
            onChanged: (value) => setState(() => _selectedDays = value.round()),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('3 ngày', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              Text('$_selectedDays ngày', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.success)),
              Text('14 ngày', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 20),

          // Minutes
          Text('Thời gian học mỗi ngày', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Slider(
            value: _selectedMinutes.toDouble(),
            min: 15,
            max: 120,
            divisions: 7,
            label: '$_selectedMinutes phút',
            activeColor: AppColors.success,
            onChanged: (value) => setState(() => _selectedMinutes = value.round()),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('15 phút', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              Text('$_selectedMinutes phút', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.success)),
              Text('2 giờ', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 32),

          // Generate Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _generatePlan,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_awesome),
                  SizedBox(width: 8),
                  Text('Tạo lộ trình với AI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanView(AIStudyPlanState state) {
    final selectedDay = state.planDays[state.selectedDayIndex];
    return Column(
      children: [
        // Plan Summary
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: AppColors.success.withValues(alpha: 0.1),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.success),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${state.planDays.length} ngày • ~${state.planDays.fold<int>(0, (sum, d) => sum + d.estimatedMinutes)} phút tổng',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.success),
                ),
              ),
              TextButton(
                onPressed: () => ref.read(aiStudyPlanProvider.notifier).clear(),
                child: const Text('Tạo mới'),
              ),
            ],
          ),
        ),

        // Day Tabs
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: state.planDays.length,
            itemBuilder: (context, index) {
              final day = state.planDays[index];
              final isSelected = index == state.selectedDayIndex;
              return GestureDetector(
                onTap: () => ref.read(aiStudyPlanProvider.notifier).selectDay(index),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.success : Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? AppColors.success : AppColors.divider,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Ngày ${day.day}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '~${day.estimatedMinutes}p',
                        style: TextStyle(
                          fontSize: 11,
                          color: isSelected ? Colors.white70 : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Day Content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedDay.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.timer, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '~${selectedDay.estimatedMinutes} phút',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(width: 16),
                    const Icon(Icons.task_alt, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '${selectedDay.tasks.length} hoạt động',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Tasks
                ...selectedDay.tasks.asMap().entries.map((entry) {
                  final task = entry.value;
                  return _buildTaskCard(context, task, entry.key);
                }),

                const SizedBox(height: 24),

                // Encouragement
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.xpGold.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.xpGold.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Text('💪', style: TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Hoàn thành hết để nhận thưởng!',
                              style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.xpGold),
                            ),
                            Text(
                              'Kiên trì học mỗi ngày, bạn sẽ đạt được mục tiêu!',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskCard(BuildContext context, StudyTask task, int index) {
    final iconData = _getTaskIcon(task.type);
    final color = _getTaskColor(task.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(iconData, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _getTaskTypeLabel(task.type),
                        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (task.xpReward != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '+${task.xpReward} XP',
                        style: const TextStyle(color: AppColors.xpGold, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  task.taskTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                if (task.courseName != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    task.courseName!,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          _buildTaskAction(context, task),
        ],
      ),
    );
  }

  Widget _buildTaskAction(BuildContext context, StudyTask task) {
    switch (task.type) {
      case 'lesson':
        return IconButton(
          icon: const Icon(Icons.play_circle_fill, color: AppColors.primary, size: 32),
          onPressed: () {
            // Try to extract courseId and lessonId from taskId
            // Format: course_flutter_basic_lesson_0
            final parts = task.taskId.split('_lesson_');
            if (parts.length == 2) {
              final courseId = parts[0].replaceAll('_', ' ');
              context.push('/lesson/${Uri.encodeComponent(courseId)}/${Uri.encodeComponent(task.taskId)}');
            }
          },
        );
      case 'quiz':
        return IconButton(
          icon: const Icon(Icons.quiz, color: AppColors.secondary, size: 32),
          onPressed: () => context.push('/quiz/${Uri.encodeComponent(task.taskId)}'),
        );
      default:
        return IconButton(
          icon: const Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 16),
          onPressed: () {},
        );
    }
  }

  IconData _getTaskIcon(String type) {
    switch (type) {
      case 'lesson': return Icons.play_circle_outline;
      case 'quiz': return Icons.quiz_outlined;
      case 'exercise': return Icons.edit_note;
      case 'review': return Icons.replay;
      default: return Icons.task_alt;
    }
  }

  Color _getTaskColor(String type) {
    switch (type) {
      case 'lesson': return AppColors.primary;
      case 'quiz': return AppColors.secondary;
      case 'exercise': return AppColors.warning;
      case 'review': return AppColors.info;
      default: return AppColors.success;
    }
  }

  String _getTaskTypeLabel(String type) {
    switch (type) {
      case 'lesson': return '📖 BÀI HỌC';
      case 'quiz': return '📝 QUIZ';
      case 'exercise': return '✏️ BÀI TẬP';
      case 'review': return '🔄 ÔN TẬP';
      default: return '📋 TASK';
    }
  }
}
