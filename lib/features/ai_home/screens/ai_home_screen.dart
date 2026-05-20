import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../../ai_study_plan/providers/ai_study_plan_provider.dart';

class AIHomeScreen extends ConsumerStatefulWidget {
  const AIHomeScreen({super.key});

  @override
  ConsumerState<AIHomeScreen> createState() => _AIHomeScreenState();
}

class _AIHomeScreenState extends ConsumerState<AIHomeScreen> {
  @override
  void initState() {
    super.initState();
    // Pre-load progress analysis
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user != null) {
        ref.read(aiProgressAnalysisProvider.notifier).analyzeProgress(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final analysisState = ref.watch(aiProgressAnalysisProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: AppColors.primary),
            SizedBox(width: 8),
            Text('AI Học Tập'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (user != null) {
                ref.read(aiProgressAnalysisProvider.notifier).analyzeProgress(user.id);
              }
            },
            tooltip: 'Làm mới phân tích',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AI Insights Card
            _buildInsightsCard(context, analysisState),
            const SizedBox(height: 24),

            // AI Features Grid
            Text('Tính năng AI', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildFeaturesGrid(context),
            const SizedBox(height: 24),

            // AI Tips
            _buildTipsCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightsCard(BuildContext context, AIProgressAnalysisState state) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.insights, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Phân tích của AI',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Dựa trên tiến độ học tập của bạn',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              const Spacer(),
              if (state.isLoading)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (state.error != null)
            Text(
              '⚠️ ${state.error}',
              style: const TextStyle(color: Colors.white70),
            )
          else if (state.analysis != null)
            Text(
              state.analysis!,
              style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
              maxLines: 8,
              overflow: TextOverflow.ellipsis,
            )
          else if (!state.isLoading)
            const Text(
              'Đang phân tích tiến độ học tập...',
              style: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic),
            ),
        ],
      ),
    );
  }

  Widget _buildFeaturesGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.1,
      children: [
        _AIFeatureCard(
          icon: Icons.quiz,
          title: 'Tạo Quiz AI',
          subtitle: 'Sinh bài kiểm tra tự động',
          color: AppColors.primary,
          gradientColors: const [Color(0xFF6C63FF), Color(0xFF9D97FF)],
          onTap: () => context.push('/ai-quiz'),
        ),
        _AIFeatureCard(
          icon: Icons.edit_note,
          title: 'Bài tập AI',
          subtitle: 'Luyện tập thông minh',
          color: AppColors.secondary,
          gradientColors: const [Color(0xFFFF6B6B), Color(0xFFFF9999)],
          onTap: () => context.push('/ai-exercise'),
        ),
        _AIFeatureCard(
          icon: Icons.route,
          title: 'Lộ trình học',
          subtitle: 'Kế hoạch cá nhân hóa',
          color: AppColors.success,
          gradientColors: const [Color(0xFF4CAF50), Color(0xFF81C784)],
          onTap: () => context.push('/ai-study-plan'),
        ),
        _AIFeatureCard(
          icon: Icons.psychology,
          title: 'Chat AI',
          subtitle: 'Hỏi đáp thông minh',
          color: AppColors.warning,
          gradientColors: const [Color(0xFFFF9800), Color(0xFFFFB74D)],
          onTap: () => context.go('/chat'),
        ),
      ],
    );
  }

  Widget _buildTipsCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.lightbulb, color: AppColors.info),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mẹo học tập',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.info,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sử dụng AI để tạo quiz ôn tập trước khi làm bài kiểm tra thật. Kết hợp học lý thuyết với thực hành để ghi nhớ lâu hơn!',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AIFeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const _AIFeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
