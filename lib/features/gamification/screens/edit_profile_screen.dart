import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/common/loading_state.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../services/storage_service.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  bool _isLoading = false;
  bool _isUploadingPhoto = false;
  String? _newPhotoUrl;
  bool _emailChanged = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _nameController = TextEditingController(text: user?.displayName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadPhoto() async {
    setState(() => _isUploadingPhoto = true);
    try {
      final url = await StorageService.instance.uploadProfilePhoto();
      if (url != null && mounted) {
        setState(() => _newPhotoUrl = url);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã tải ảnh lên thành công'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi tải ảnh: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final authNotifier = ref.read(authStateProvider.notifier);
      final user = ref.read(currentUserProvider);

      if (user == null) return;

      if (_nameController.text.trim() != user.displayName) {
        await authNotifier.updateDisplayName(_nameController.text.trim());
      }

      if (_newPhotoUrl != null) {
        await authNotifier.updatePhotoUrl(_newPhotoUrl!);
      }

      if (_emailChanged && _emailController.text.trim() != user.email) {
        final success = await authNotifier.updateEmail(_emailController.text.trim());
        if (!success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Không thể đổi email. Vui lòng đăng nhập lại.'), backgroundColor: AppColors.warning),
          );
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật hồ sơ thành công!'), backgroundColor: AppColors.success),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chỉnh sửa hồ sơ'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            TextButton(onPressed: _saveProfile, child: const Text('Lưu')),
        ],
      ),
      body: user == null
          ? const LoadingState()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Avatar
                    Stack(
                      children: [
                        GestureDetector(
                          onTap: _pickAndUploadPhoto,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.primary, width: 3),
                            ),
                            child: CircleAvatar(
                              radius: 60,
                              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                              backgroundImage: _newPhotoUrl != null
                                  ? NetworkImage(_newPhotoUrl!)
                                  : user.photoUrl != null
                                      ? NetworkImage(user.photoUrl!)
                                      : null,
                              child: _isUploadingPhoto
                                  ? const CircularProgressIndicator()
                                  : _newPhotoUrl == null && user.photoUrl == null
                                      ? Text(user.displayName[0].toUpperCase(),
                                          style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.primary))
                                      : null,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _pickAndUploadPhoto,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                              child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _pickAndUploadPhoto,
                      child: const Text('Đổi ảnh đại diện'),
                    ),
                    const SizedBox(height: 24),

                    // Stats card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatItem(label: 'Cấp độ', value: 'Lv.${user.level}', icon: Icons.star, color: AppColors.xpGold),
                          _StatItem(label: 'XP', value: '${user.xp}', icon: Icons.bolt, color: AppColors.primary),
                          _StatItem(label: 'Streak', value: '${user.streak}', icon: Icons.local_fire_department, color: AppColors.streakOrange),
                          _StatItem(label: 'Huy hiệu', value: '${user.badges.length}', icon: Icons.emoji_events, color: AppColors.badgeGold),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Form fields
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Thông tin cá nhân', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Tên hiển thị',
                              prefixIcon: Icon(Icons.person_outline),
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Tên không được để trống';
                              }
                              if (value.trim().length < 2) {
                                return 'Tên phải có ít nhất 2 ký tự';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email_outlined),
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (v) => _emailChanged = true,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Email không được để trống';
                              }
                              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                return 'Email không hợp lệ';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Quick actions
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.lock_outline, color: AppColors.primary),
                            title: const Text('Đổi mật khẩu'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _showChangePasswordDialog(context),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.history, color: AppColors.primary),
                            title: const Text('Lịch sử học tập'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _showLearningHistoryDialog(context, user),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.analytics_outlined, color: AppColors.primary),
                            title: const Text('Thống kê chi tiết'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _showStatsDialog(context, user),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    AppButton(
                      text: 'Lưu thay đổi',
                      onPressed: _isLoading ? null : _saveProfile,
                      isFullWidth: true,
                      size: AppButtonSize.large,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Đổi mật khẩu'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: currentCtrl, obscureText: true,
                    decoration: const InputDecoration(labelText: 'Mật khẩu hiện tại', prefixIcon: Icon(Icons.lock))),
                const SizedBox(height: 12),
                TextField(controller: newCtrl, obscureText: true,
                    decoration: const InputDecoration(labelText: 'Mật khẩu mới', prefixIcon: Icon(Icons.lock_open))),
                const SizedBox(height: 12),
                TextField(controller: confirmCtrl, obscureText: true,
                    decoration: const InputDecoration(labelText: 'Xác nhận mật khẩu mới', prefixIcon: Icon(Icons.lock_outline))),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (newCtrl.text != confirmCtrl.text) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mật khẩu xác nhận không khớp')));
                        return;
                      }
                      if (newCtrl.text.length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mật khẩu phải có ít nhất 6 ký tự')));
                        return;
                      }
                      setDialogState(() => isLoading = true);
                      try {
                        final success = await ref.read(authStateProvider.notifier).updatePassword(newCtrl.text);
                        if (mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(success ? 'Đổi mật khẩu thành công!' : 'Lỗi đổi mật khẩu'), backgroundColor: success ? AppColors.success : AppColors.error),
                          );
                        }
                      } finally {
                        if (mounted) setDialogState(() => isLoading = false);
                      }
                    },
              child: isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Xác nhận'),
            ),
          ],
        ),
      ),
    );
  }

  void _showLearningHistoryDialog(BuildContext context, dynamic user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lịch sử học tập'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _HistoryItem(icon: Icons.menu_book, label: 'Khóa học đã hoàn thành', value: '${user.completedCourses.length}'),
              _HistoryItem(icon: Icons.play_lesson, label: 'Bài học đã học', value: '${user.completedLessons.length}'),
              _HistoryItem(icon: Icons.calendar_today, label: 'Ngày tham gia', value: _formatDate(user.createdAt)),
              _HistoryItem(icon: Icons.update, label: 'Hoạt động gần nhất', value: _formatDate(user.lastActiveDate)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Đóng')),
        ],
      ),
    );
  }

  void _showStatsDialog(BuildContext context, dynamic user) {
    final xpToNextLevel = _xpForLevel(user.level + 1) - user.xp;
    final progress = user.xp / _xpForLevel(user.level + 1);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thống kê chi tiết'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(value: progress, backgroundColor: AppColors.divider, color: AppColors.xpGold),
              const SizedBox(height: 8),
              Text('$xpToNextLevel XP đến Level ${user.level + 1}', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 16),
              _HistoryItem(icon: Icons.star, label: 'Tổng XP', value: '${user.xp}'),
              _HistoryItem(icon: Icons.local_fire_department, label: 'Streak hiện tại', value: '${user.streak} ngày'),
              _HistoryItem(icon: Icons.emoji_events, label: 'Huy hiệu đã đạt', value: '${user.badges.length}'),
              _HistoryItem(icon: Icons.check_circle, label: 'Bài học hoàn thành', value: '${user.completedLessons.length}'),
              _HistoryItem(icon: Icons.school, label: 'Khóa học hoàn thành', value: '${user.completedCourses.length}'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Đóng')),
        ],
      ),
    );
  }

  int _xpForLevel(int level) {
    if (level <= 1) return 0;
    return ((level - 1) * level * 50);
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatItem({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16)),
        Text(label, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _HistoryItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
