import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/common/app_text_field.dart';

class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin')));
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (_emailController.text == 'admin@elearning.com' && _passwordController.text == 'admin123') {
      if (mounted) context.go('/admin');
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email hoặc mật khẩu không đúng')));
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.admin_panel_settings, size: 80, color: AppColors.primary),
              const SizedBox(height: 24),
              Text('Admin Login', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text('Đăng nhập để quản lý khóa học', style: TextStyle(color: AppColors.textSecondary), textAlign: TextAlign.center),
              const SizedBox(height: 48),
              AppTextField(controller: _emailController, label: 'Email', hint: 'admin@elearning.com', prefixIcon: const Icon(Icons.email), keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              AppTextField(controller: _passwordController, label: 'Mật khẩu', hint: '••••••', prefixIcon: const Icon(Icons.lock), obscureText: true),
              const SizedBox(height: 24),
              AppButton(text: 'Đăng nhập', onPressed: _handleLogin, isLoading: _isLoading, isFullWidth: true),
              const SizedBox(height: 16),
              TextButton(onPressed: () => context.go('/login'), child: const Text('Quay lại trang người dùng')),
            ],
          ),
        ),
      ),
    );
  }
}
