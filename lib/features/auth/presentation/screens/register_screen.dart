import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/widgets/app_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _turfNameController = TextEditingController(text: 'Sabdi Bhai Bhai Turf Zone');
  final _adminNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();

  @override
  void dispose() {
    _turfNameController.dispose();
    _adminNameController.dispose();
    _phoneController.dispose();
    _passController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.registerTitle),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3CD),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Color(0xFF856404), size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.adminNotice,
                      style: TextStyle(fontSize: 12, color: Color(0xFF856404), fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            AppTextField(label: AppStrings.turfName, controller: _turfNameController),
            AppTextField(label: AppStrings.adminName, hint: 'আপনার নাম', controller: _adminNameController),
            AppTextField(label: AppStrings.phone, hint: '01XXX-XXXXXX', controller: _phoneController, keyboardType: TextInputType.phone),
            AppTextField(label: AppStrings.password, hint: '••••••••', controller: _passController, obscureText: true),
            AppTextField(label: AppStrings.confirmPassword, hint: '••••••••', controller: _confirmPassController, obscureText: true),
            const SizedBox(height: AppSizes.md),
            ElevatedButton(
              onPressed: () => context.go('/bookings'),
              child: const Text(AppStrings.openAccount),
            ),
            const SizedBox(height: AppSizes.md),
            Center(
              child: TextButton(
                onPressed: () => context.pop(),
                child: const Text(
                  '${AppStrings.hasAccount} ${AppStrings.login}',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
