import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/buttons/app_button.dart';

class QuizResultScreen extends ConsumerWidget {
  final String lessonId;
  final int score;
  final int total;
  final List<int>? userAnswers;

  const QuizResultScreen({
    super.key,
    required this.lessonId,
    required this.score,
    required this.total,
    this.userAnswers,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final percentage = (score / total * 100).round();
    final isPass = percentage >= 70;
    final xpEarned = isPass ? (percentage == 100 ? 50 : 30) : 10;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: isPass ? AppColors.success.withValues(alpha: 0.1) : AppColors.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPass ? Icons.emoji_events : Icons.refresh,
                  size: 80,
                  color: isPass ? AppColors.success : AppColors.error,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                isPass ? 'Chúc mừng! 🎉' : 'Cố gắng hơn! 💪',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                'Bạn trả lời đúng $score/$total câu',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: isPass ? AppColors.success.withValues(alpha: 0.15) : AppColors.error.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  '$percentage%',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: isPass ? AppColors.success : AppColors.error,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.xpGold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('⭐', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 8),
                    Text(
                      '+$xpEarned XP',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.xpGold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              AppButton(
                text: 'Tiếp tục học',
                onPressed: () => context.go('/home'),
                isFullWidth: true,
                size: AppButtonSize.large,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'Làm lại',
                      onPressed: () => context.go('/quiz/$lessonId'),
                      variant: AppButtonVariant.outline,
                      isFullWidth: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      text: 'Xem lại',
                      onPressed: () => context.push('/quiz-review/$lessonId/$score/$total', extra: userAnswers ?? []),
                      variant: AppButtonVariant.text,
                      isFullWidth: true,
                      icon: Icons.visibility,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
