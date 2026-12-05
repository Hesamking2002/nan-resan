import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nan_resan/services/auth_service.dart';
import 'package:nan_resan/screens/auth/register_screen.dart';
import 'package:nan_resan/screens/customer/customer_home.dart';
import 'package:nan_resan/screens/admin/admin_home.dart';
import 'package:nan_resan/theme/app_theme.dart';
import 'package:nan_resan/widgets/custom_button.dart';

class LoginScreen extends StatefulWidget {
  final bool showPending;
  const LoginScreen({super.key, this.showPending = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_phoneController.text.trim().isEmpty || _passwordController.text.isEmpty) {
      setState(() => _error = 'لطفاً شماره و رمز عبور را وارد کنید');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final auth = Provider.of<AuthService>(context, listen: false);
    final error = await auth.login(
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (error != null) {
      setState(() => _error = error);
      return;
    }

    // Wait for user to load
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    if (auth.isAdmin) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AdminHome()),
      );
    } else if (auth.isApproved) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const CustomerHome()),
      );
    } else {
      setState(() => _error = 'حساب شما هنوز توسط مدیر تأیید نشده است');
      await auth.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              const Icon(
                Icons.bakery_dining,
                size: 80,
                color: AppTheme.primaryDark,
              ),
              const SizedBox(height: 16),
              const Text(
                'ورود به نان‌رسان',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'سیستم سفارش نان ساختمان',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.textSecondary,
                ),
              ),
              if (widget.showPending) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.warning.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.warning),
                  ),
                  child: const Text(
                    'حساب شما در انتظار تأیید مدیر است. لطفاً صبر کنید.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textPrimary),
                  ),
                ),
              ],
              const SizedBox(height: 40),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'شماره موبایل',
                  prefixIcon: Icon(Icons.phone),
                  hintText: '09123456789',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'رمز عبور',
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: const TextStyle(color: AppTheme.error, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 32),
              CustomButton(
                text: 'ورود',
                isLoading: _isLoading,
                onPressed: _login,
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
                  );
                },
                child: const Text(
                  'حساب ندارید؟ ثبت‌نام کنید',
                  style: TextStyle(
                    color: AppTheme.primaryDark,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
