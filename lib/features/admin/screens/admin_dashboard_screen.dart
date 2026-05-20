import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => context.go('/admin/login'))],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Quản lý', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                _AdminCard(
                  icon: Icons.menu_book,
                  title: 'Khóa học',
                  subtitle: 'Quản lý danh sách khóa học',
                  color: AppColors.primary,
                  onTap: () => context.push('/admin/courses'),
                ),
                _AdminCard(
                  icon: Icons.article,
                  title: 'Bài học',
                  subtitle: 'Quản lý bài học',
                  color: AppColors.secondary,
                  onTap: () => context.push('/admin/lessons'),
                ),
                _AdminCard(
                  icon: Icons.quiz,
                  title: 'Quiz',
                  subtitle: 'Quản lý câu hỏi',
                  color: AppColors.warning,
                  onTap: () => context.push('/admin/quizzes'),
                ),
                _AdminCard(
                  icon: Icons.people,
                  title: 'Người dùng',
                  subtitle: 'Quản lý tài khoản',
                  color: AppColors.success,
                  onTap: () => context.push('/admin/users'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _AdminCard({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color)),
            Text(subtitle, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
