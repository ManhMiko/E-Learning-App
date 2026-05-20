import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../auth/providers/auth_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notifications = true;
  bool _soundEffects = true;
  bool _dailyReminder = true;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;
    final langState = ref.watch(languageProvider);
    final languageName = langState.language == AppLanguage.vietnamese ? 'Tiếng Việt' : 'English';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cài đặt'),
      ),
      body: ListView(
        children: [
          _buildSectionHeader('Tài khoản'),
          _buildListTile(
            icon: Icons.person_outline,
            title: 'Hồ sơ cá nhân',
            subtitle: user?.displayName ?? 'Chưa đăng nhập',
            onTap: () => context.push('/profile'),
            trailing: const Icon(Icons.chevron_right),
          ),
          _buildListTile(
            icon: Icons.lock_outline,
            title: 'Đổi mật khẩu',
            subtitle: 'Cập nhật mật khẩu mới',
            onTap: () => _showChangePasswordDialog(context),
            trailing: const Icon(Icons.chevron_right),
          ),
          _buildListTile(
            icon: Icons.email_outlined,
            title: 'Đổi email',
            subtitle: user?.email ?? '',
            onTap: () => _showChangeEmailDialog(context),
            trailing: const Icon(Icons.chevron_right),
          ),

          _buildSectionHeader('Giao diện'),
          _buildSwitchTile(
            icon: Icons.dark_mode_outlined,
            title: 'Chế độ tối',
            subtitle: isDarkMode ? 'Đang bật chế độ tối' : 'Đang bật chế độ sáng',
            value: isDarkMode,
            onChanged: (v) => ref.read(themeModeProvider.notifier).setThemeMode(v ? ThemeMode.dark : ThemeMode.light),
          ),

          _buildSectionHeader('Thông báo'),
          _buildSwitchTile(
            icon: Icons.notifications_outlined,
            title: 'Thông báo',
            subtitle: 'Nhận thông báo từ ứng dụng',
            value: _notifications,
            onChanged: (v) => setState(() => _notifications = v),
          ),
          _buildSwitchTile(
            icon: Icons.music_note_outlined,
            title: 'Âm thanh',
            subtitle: 'Bật hiệu ứng âm thanh',
            value: _soundEffects,
            onChanged: (v) => setState(() => _soundEffects = v),
          ),
          _buildSwitchTile(
            icon: Icons.alarm_outlined,
            title: 'Nhắc nhở hàng ngày',
            subtitle: 'Nhắc học mỗi ngày',
            value: _dailyReminder,
            onChanged: (v) => setState(() => _dailyReminder = v),
          ),

          _buildSectionHeader('Hỗ trợ'),
          _buildListTile(
            icon: Icons.help_outline,
            title: 'Trung tâm trợ giúp',
            subtitle: 'Câu hỏi thường gặp',
            onTap: () => _showHelpDialog(context),
            trailing: const Icon(Icons.chevron_right),
          ),
          _buildListTile(
            icon: Icons.feedback_outlined,
            title: 'Góp ý',
            subtitle: 'Phản hồi về ứng dụng',
            onTap: () => _showFeedbackDialog(context),
            trailing: const Icon(Icons.chevron_right),
          ),
          _buildListTile(
            icon: Icons.star_outline,
            title: 'Đánh giá ứng dụng',
            subtitle: 'Đánh giá 5 sao trên Store',
            onTap: () {},
            trailing: const Icon(Icons.chevron_right),
          ),

          _buildSectionHeader('Khác'),
          _buildListTile(
            icon: Icons.info_outline,
            title: 'Giới thiệu',
            subtitle: 'Phiên bản 1.0.0',
            onTap: () => _showAboutDialog(context),
            trailing: const Icon(Icons.chevron_right),
          ),
          _buildListTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Chính sách bảo mật',
            subtitle: 'Xem chính sách bảo mật',
            onTap: () {},
            trailing: const Icon(Icons.chevron_right),
          ),
          _buildListTile(
            icon: Icons.description_outlined,
            title: 'Điều khoản sử dụng',
            subtitle: 'Điều khoản dịch vụ',
            onTap: () {},
            trailing: const Icon(Icons.chevron_right),
          ),
          _buildListTile(
            icon: Icons.language_outlined,
            title: 'Ngôn ngữ',
            subtitle: languageName,
            onTap: () => _showLanguageDialog(context),
            trailing: const Icon(Icons.chevron_right),
          ),
          _buildListTile(
            icon: Icons.delete_sweep_outlined,
            title: 'Xóa bộ nhớ đệm',
            subtitle: 'Giải phóng dung lượng',
            onTap: () => _showClearCacheDialog(context),
            trailing: const Icon(Icons.chevron_right),
          ),
          _buildListTile(
            icon: Icons.download_outlined,
            title: 'Xuất dữ liệu',
            subtitle: 'Tải dữ liệu học tập',
            onTap: () => _showExportDataDialog(context),
            trailing: const Icon(Icons.chevron_right),
          ),

          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppButton(
              text: 'Đăng xuất',
              onPressed: () => _showLogoutDialog(context),
              variant: AppButtonVariant.outline,
              isFullWidth: true,
              icon: Icons.logout,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AppButton(
              text: 'Xóa tài khoản',
              onPressed: () => _showDeleteAccountDialog(context),
              variant: AppButtonVariant.text,
              isFullWidth: true,
              icon: Icons.delete_forever,
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        trailing: trailing,
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SwitchListTile(
        secondary: Icon(icon, color: AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đổi mật khẩu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: currentController, obscureText: true, decoration: const InputDecoration(labelText: 'Mật khẩu hiện tại')),
            const SizedBox(height: 12),
            TextField(controller: newController, obscureText: true, decoration: const InputDecoration(labelText: 'Mật khẩu mới')),
            const SizedBox(height: 12),
            TextField(controller: confirmController, obscureText: true, decoration: const InputDecoration(labelText: 'Xác nhận mật khẩu mới')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              if (newController.text != confirmController.text) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mật khẩu xác nhận không khớp')));
                return;
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã gửi yêu cầu đổi mật khẩu')));
            },
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
  }

  void _showChangeEmailDialog(BuildContext context) {
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đổi email'),
        content: TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email mới'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã gửi xác minh email mới')));
            },
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Trung tâm trợ giúp'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _HelpItem(question: 'Làm sao để đăng ký khóa học?', answer: 'Vào mục Khóa học, chọn khóa học bạn muốn và nhấn Đăng ký.'),
              SizedBox(height: 12),
              _HelpItem(question: 'Làm sao để kiếm XP?', answer: 'Hoàn thành bài học, làm quiz và duy trì streak để kiếm XP.'),
              SizedBox(height: 12),
              _HelpItem(question: 'Cách liên hệ hỗ trợ?', answer: 'Gửi email đến support@elearning.com hoặc nhắn tin qua ứng dụng.'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng')),
        ],
      ),
    );
  }

  void _showFeedbackDialog(BuildContext context) {
    final feedbackController = TextEditingController();
    int rating = 5;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Góp ý'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Bạn hài lòng với ứng dụng không?'),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) => IconButton(
                    icon: Icon(i < rating ? Icons.star : Icons.star_border, color: AppColors.xpGold, size: 32),
                    onPressed: () => setDialogState(() => rating = i + 1),
                  )),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: feedbackController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Nhập góp ý của bạn...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cảm ơn bạn đã góp ý!')));
              },
              child: const Text('Gửi'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'E-Learning',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.school, color: Colors.white, size: 36),
      ),
      children: [
        const Text('Ứng dụng học tập trực tuyến với AI.\n\nTích hợp chatbot AI, gamification, và quiz tương tác.'),
      ],
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final langNotifier = ref.read(languageProvider.notifier);
    final langState = ref.read(languageProvider);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ngôn ngữ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageTile(
              language: 'Tiếng Việt',
              flag: '🇻🇳',
              isSelected: langState.language == AppLanguage.vietnamese,
              onTap: () {
                langNotifier.setLanguage(AppLanguage.vietnamese);
                Navigator.pop(dialogContext);
              },
            ),
            _LanguageTile(
              language: 'English',
              flag: '🇺🇸',
              isSelected: langState.language == AppLanguage.english,
              onTap: () {
                langNotifier.setLanguage(AppLanguage.english);
                Navigator.pop(dialogContext);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa bộ nhớ đệm'),
        content: const Text('Bạn có chắc muốn xóa bộ nhớ đệm? Hành động này sẽ không xóa dữ liệu học tập của bạn.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa bộ nhớ đệm')));
            },
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _showExportDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xuất dữ liệu'),
        content: const Text('Bạn có thể xuất dữ liệu học tập của mình dưới dạng file để lưu trữ.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đang chuẩn bị xuất dữ liệu...')));
            },
            child: const Text('Xuất'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc muốn đăng xuất?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authStateProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa tài khoản'),
        content: const Text(
          'Bạn có chắc muốn xóa tài khoản? Hành động này không thể hoàn tác.\n\nTất cả dữ liệu học tập, XP và huy hiệu sẽ bị mất.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã gửi yêu cầu xóa tài khoản')));
            },
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}

class _HelpItem extends StatelessWidget {
  final String question;
  final String answer;

  const _HelpItem({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(answer, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      ],
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final String language;
  final String flag;
  final bool isSelected;
  final VoidCallback? onTap;

  const _LanguageTile({required this.language, required this.flag, required this.isSelected, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text(flag, style: const TextStyle(fontSize: 24)),
      title: Text(language),
      trailing: isSelected ? const Icon(Icons.check, color: AppColors.primary) : null,
      onTap: onTap ?? () => Navigator.pop(context),
    );
  }
}
