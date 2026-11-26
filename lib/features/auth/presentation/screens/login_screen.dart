import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/route_names.dart';
import '../../../../shared/widgets/app_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idController = TextEditingController(text: 'admin');
  final _passController = TextEditingController(text: '123456');
  bool _obscure = true;

  @override
  void dispose() {
    _idController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _login() {
    context.go('/bookings');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(AppSizes.xl, AppSizes.xxxl, AppSizes.xl, AppSizes.xxxl),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(AppSizes.radiusXl),
                    bottomRight: Radius.circular(AppSizes.radiusXl),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSizes.md),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      ),
                      child: const Icon(Icons.sports_soccer_rounded, color: AppColors.primary, size: 36),
                    ),
                    const SizedBox(height: AppSizes.lg),
                    const Text(
                      AppStrings.appName,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      AppStrings.appSubtitleBn,
                      style: TextStyle(fontSize: 14, color: Colors.white70),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(AppSizes.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      AppStrings.loginTitle,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink),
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
                        icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},
                        child: const Text(AppStrings.forgotPassword, style: TextStyle(color: AppColors.primary)),
                      ),
                    ),
                    const SizedBox(height: AppSizes.sm),
                    ElevatedButton(
                      onPressed: _login,
                      child: const Text(AppStrings.login),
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
                          Icon(Icons.info_outline_rounded, color: Color(0xFF1A73E8), size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              AppStrings.managerNotice,
                              style: TextStyle(fontSize: 12, color: Color(0xFF174EA6)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.xl),

                    Center(
                      child: TextButton(
                        onPressed: () => context.pushNamed(RouteNames.register),
                        child: const Text(
                          '${AppStrings.noAccount} ${AppStrings.register}',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary),
                        ),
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
