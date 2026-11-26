import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/user_role.dart';
import '../../../../core/router/route_names.dart';
import '../../../../shared/widgets/liquid_glass_container.dart';
import '../../../../shared/widgets/turf_header_background.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamMembers = ref.watch(teamMembersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LiquidGlassBackground(
        child: Column(
          children: [
          // Top Lush Turf Stadium Header with Profile
          TurfHeaderBackground(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.md, AppSizes.lg, AppSizes.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TurfHeaderBrandTitle(
                    pageTitle: AppStrings.settings,
                  ),
                  const SizedBox(height: AppSizes.lg),
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: Color(0xFFE8F5E9),
                        child: Text(
                          'আ',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'আব্দুল আজিজ',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'অ্যাডমিন · 01XXX-XXXXXX',
                              style: TextStyle(fontSize: 12, color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                        ),
                        child: const Text(
                          'অ্যাডমিন',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

            // Scrollable Content
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.lg, AppSizes.lg, 96),
                children: [
                  // Team & Accounts Card (Page 10)
                  const Text(
                    AppStrings.teamAndAccounts,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
                  ),
                  const SizedBox(height: AppSizes.sm),

                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Material(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                      child: Column(
                        children: [
                          ...teamMembers.map((m) {
                            return ListTile(
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: const Color(0xFFE8F5E9),
                              child: Text(
                                m.name.substring(0, 1),
                                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                              ),
                            ),
                            title: Text(m.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: m.role == UserRole.manager ? const Color(0xFFE8F0FE) : const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                              ),
                              child: Text(
                                m.role.labelBn,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: m.role == UserRole.manager ? const Color(0xFF1967D2) : AppColors.paidFg,
                                ),
                              ),
                            ),
                          );
                        }),
                        Padding(
                          padding: const EdgeInsets.all(AppSizes.md),
                          child: Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => context.pushNamed(RouteNames.createAccount),
                                  style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
                                  child: const Text(AppStrings.createManager, style: TextStyle(fontSize: 13)),
                                ),
                              ),
                              const SizedBox(width: AppSizes.sm),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => context.pushNamed(RouteNames.createAccount),
                                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                                  child: const Text(AppStrings.addSupervisor, style: TextStyle(fontSize: 13)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                  const Text(
                    'শুধু অ্যাডমিন ম্যানেজার তৈরি ও আইডি-পাসওয়ার্ড সেট করতে পারেন। ম্যানেজার নিজের অধীনে সুপারভাইজার যোগ করেন।',
                    style: TextStyle(fontSize: 11, color: AppColors.textTertiary),
                  ),
                  const SizedBox(height: AppSizes.xl),

                  // Other Settings
                  const Text(
                    'অন্যান্য',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
                  ),
                  const SizedBox(height: AppSizes.sm),

                  _settingRow(Icons.notifications_none_rounded, AppStrings.notificationSettings, () {}),
                  const SizedBox(height: 8),
                  _settingRow(Icons.table_chart_outlined, AppStrings.slotPriceSettings, () {
                    context.pushNamed(RouteNames.slotPriceSettings);
                  }),
                  const SizedBox(height: 8),
                  _settingRow(
                    Icons.logout_rounded,
                    AppStrings.logout,
                    () => context.go('/login'),
                    textColor: const Color(0xFFC62828),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingRow(IconData icon, String label, VoidCallback onTap, {Color? textColor}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: textColor ?? AppColors.ink),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor ?? AppColors.ink,
            ),
          ),
          trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
        ),
      ),
    );
  }
}
