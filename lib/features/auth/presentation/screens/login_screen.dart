import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/auth_error_helper.dart';
import '../../../../shared/widgets/app_error_dialog.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/turf_header_background.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _idController = TextEditingController();
  final _passController = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _idController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_isLoading) return;
    final id = _idController.text.trim();
    final password = _passController.text;

    if (id.isEmpty || password.isEmpty) {
      await AppErrorDialog.show(
        context,
        title: 'তথ্য অসম্পূর্ণ',
        message: 'অনুগ্রহ করে আপনার ইউজার আইডি এবং পাসওয়ার্ড লিখুন।',
        icon: Icons.info_outline_rounded,
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final ok = await ref.read(authRepositoryProvider).login(id, password);
      if (ok && mounted) {
        context.go('/bookings');
      }
    } catch (e) {
      if (!mounted) return;
      final info = AuthErrorHelper.parse(e);
      await AppErrorDialog.show(
        context,
        title: info.title,
        message: info.message,
        icon: info.icon,
        onRetry: info.isRetryable ? _login : null,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Header extending smoothly behind the status bar
              TurfHeaderBackground(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppSizes.radiusXl),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.xl,
                      AppSizes.xl,
                      AppSizes.xl,
                      AppSizes.xxxl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.primaryDark,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.45),
                              width: 1.5,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12.5),
                            child: Image.asset(
                              'assets/images/splash_logo.png',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.sports_soccer_rounded,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.lg),
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: TurfBrandWordmark(
                            fontSize: 24,
                            stacked: true,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          AppStrings.appSubtitleBn,
                          style: TextStyle(fontSize: 14, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(AppSizes.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      AppStrings.loginTitle,
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink),
                    ),
                    const SizedBox(height: AppSizes.lg),
                    AppTextField(
                      label: AppStrings.userId,
                      hint: 'আপনার আইডি',
                      controller: _idController,
                    ),
                    AppTextField(
                      label: AppStrings.password,
                      hint: '••••••••',
                      controller: _passController,
                      obscureText: _obscure,
                      suffixIcon: IconButton(
                        icon: Icon(_obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          showDialog<void>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('পাসওয়ার্ড রিসেট'),
                              content: const Text(
                                'স্টাফ বা ম্যানেজার অ্যাকাউন্টের পাসওয়ার্ড ভুলে গেলে টার্ফ অ্যাডমিনের সাথে যোগাযোগ করুন অথবা Firebase Console থেকে পাসওয়ার্ড রিসেট করুন।',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('ঠিক আছে'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: const Text(AppStrings.forgotPassword,
                            style: TextStyle(color: AppColors.primary)),
                      ),
                    ),
                    const SizedBox(height: AppSizes.sm),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(AppStrings.login),
                    ),
                    const SizedBox(height: AppSizes.lg),

                    // Info note
                    Container(
                      padding: const EdgeInsets.all(AppSizes.md),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F0FE),
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              color: Color(0xFF1A73E8), size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              AppStrings.managerNotice,
                              style: TextStyle(
                                  fontSize: 12, color: Color(0xFF174EA6)),
                            ),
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
    );
  }
}
