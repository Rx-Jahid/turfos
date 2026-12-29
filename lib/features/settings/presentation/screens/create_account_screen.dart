import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/user_role.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class CreateAccountScreen extends ConsumerStatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  ConsumerState<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends ConsumerState<CreateAccountScreen> {
  UserRole _role = UserRole.manager;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _userIdController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _canAddEditBooking = true;
  bool _canViewReports = true;
  bool _canGiveDiscount = false;
  bool _obscurePassword = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _userIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _generateUserId() {
    final name = _nameController.text.trim().toLowerCase();
    final clean = name.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final prefix = clean.isNotEmpty ? clean : 'user';
    _userIdController.text = '$prefix${DateTime.now().millisecond}';
  }

  void _generatePassword() {
    _passwordController.text = 'Tk@${Helpers.generateId().substring(0, 4)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('নতুন অ্যাকাউন্ট'),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Role Selector (Page 11)
            const Text('ভূমিকা', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _role = UserRole.manager),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _role == UserRole.manager ? const Color(0xFFE8F0FE) : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                          border: _role == UserRole.manager ? Border.all(color: const Color(0xFF1967D2)) : null,
                        ),
                        child: Text(
                          'ম্যানেজার',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _role == UserRole.manager ? const Color(0xFF1967D2) : AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _role = UserRole.supervisor),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _role == UserRole.supervisor ? const Color(0xFFE8F5E9) : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        ),
                        child: Text(
                          'সুপারভাইজার',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _role == UserRole.supervisor ? AppColors.paidFg : AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.lg),

            AppTextField(label: 'নাম', controller: _nameController),
            AppTextField(label: 'ফোন নাম্বার', controller: _phoneController, keyboardType: TextInputType.phone),

            // User ID with 'অটো' button
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: AppTextField(label: 'ইউজার আইডি', controller: _userIdController),
                ),
                const SizedBox(width: AppSizes.sm),
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSizes.md + 6),
                  child: ElevatedButton(
                    onPressed: _generateUserId,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(60, 48),
                      backgroundColor: const Color(0xFFE8F5E9),
                      foregroundColor: AppColors.primary,
                    ),
                    child: const Text('অটো', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),

            // Password with 'জেনারেট' button
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'পাসওয়ার্ড',
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSizes.md + 6),
                  child: ElevatedButton(
                    onPressed: _generatePassword,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(70, 48),
                      backgroundColor: const Color(0xFFE8F0FE),
                      foregroundColor: const Color(0xFF1967D2),
                    ),
                    child: const Text('জেনারেট', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),

            // Permissions Card (Page 11)
            Container(
              padding: const EdgeInsets.all(AppSizes.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('অনুমতি', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  _permissionToggle(AppStrings.addEditBooking, _canAddEditBooking, (v) => setState(() => _canAddEditBooking = v)),
                  const Divider(color: AppColors.border, height: 1),
                  _permissionToggle(AppStrings.viewReports, _canViewReports, (v) => setState(() => _canViewReports = v)),
                  const Divider(color: AppColors.border, height: 1),
                  _permissionToggle(AppStrings.giveDiscount, _canGiveDiscount, (v) => setState(() => _canGiveDiscount = v)),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.md),

            // Info note
            Container(
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3CD),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: const Text(
                'তৈরির পর আইডি-পাসওয়ার্ড ম্যানেজারকে জানিয়ে দিন। তিনি লগইনের পর পাসওয়ার্ড বদলাতে পারবেন।',
                style: TextStyle(fontSize: 12, color: Color(0xFF856404)),
              ),
            ),
            const SizedBox(height: AppSizes.xl),

            ElevatedButton(
              onPressed: () async {
                final name = _nameController.text.trim();
                final userId = _userIdController.text.trim();
                final password = _passwordController.text;
                if (name.isEmpty || userId.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('অনুগ্রহ করে নাম ও ইউজার আইডি লিখুন')),
                  );
                  return;
                }
                if (password.length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে')),
                  );
                  return;
                }
                final online = await ConnectivityService.ensureOnline(context);
                if (!online || !context.mounted) return;
                final newMember = UserModel(
                  id: Helpers.generateId(),
                  name: name,
                  phone: _phoneController.text.trim(),
                  userId: userId,
                  role: _role,
                  turfName: 'Sabdi Bhai Bhai Turf Zone',
                  canAddEditBooking: _canAddEditBooking,
                  canViewReports: _canViewReports,
                  canGiveDiscount: _canGiveDiscount,
                );
                try {
                  await ref.read(teamMembersProvider.notifier).addMember(
                        newMember,
                        password: password,
                      );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${newMember.name} অ্যাকাউন্ট তৈরি হয়েছে!')),
                  );
                  context.pop();
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('অ্যাকাউন্ট তৈরি ব্যর্থ হয়েছে: $e')),
                  );
                }
              },
              child: const Text('অ্যাকাউন্ট তৈরি করুন'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _permissionToggle(String label, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.ink)),
          Switch(
            value: value,
            activeColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
