import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/common/xp_progress_bar.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/badge_model.dart' as badges;

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/edit-profile'),
            tooltip: 'Chỉnh sửa hồ sơ',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 16),
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primary,
              backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
              child: user.photoUrl == null
                  ? Text(user.displayName[0].toUpperCase(), style: const TextStyle(fontSize: 36, color: Colors.white, fontWeight: FontWeight.bold))
                  : null,
            ),
            const SizedBox(height: 16),
            Text(user.displayName, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            Text(user.email, style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            XpProgressBar(currentXp: user.xp, level: user.level, showLabel: true),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(child: _StatCard(icon: Icons.star, value: '${user.xp}', label: 'XP', color: AppColors.xpGold)),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(icon: Icons.local_fire_department, value: '${user.streak}', label: 'Streak', color: AppColors.streakOrange)),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(icon: Icons.emoji_events, value: '${user.badges.length}', label: 'Huy hiệu', color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 24),
            _buildSection(context, 'Huy hiệu đã đạt được', badges.Badge.allBadges, user.badges),
            const SizedBox(height: 24),
            AppButton(
              text: 'Bảng xếp hạng',
              onPressed: () => context.push('/leaderboard'),
              variant: AppButtonVariant.outline,
              icon: Icons.leaderboard,
              isFullWidth: true,
            ),
            const SizedBox(height: 8),
            if (user.isAdmin)
              AppButton(
                text: 'Quản lý Admin',
                onPressed: () => context.push('/admin'),
                variant: AppButtonVariant.outline,
                icon: Icons.admin_panel_settings,
                isFullWidth: true,
              ),
            const SizedBox(height: 16),
            AppButton(
              text: 'Đăng xuất',
              onPressed: () async {
                await ref.read(authStateProvider.notifier).signOut();
                if (context.mounted) context.go('/login');
              },
              variant: AppButtonVariant.text,
              isFullWidth: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<badges.Badge> allBadges, List<String> userBadges) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.1,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: badges.Badge.allBadges.length,
          itemBuilder: (context, index) {
            final badge = badges.Badge.allBadges[index];
            final isUnlocked = userBadges.contains(badge.id);
            return badges.BadgeCard(badge: badge, isUnlocked: isUnlocked);
          },
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard({required this.icon, required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}
