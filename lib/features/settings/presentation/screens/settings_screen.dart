import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/user_role.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/services/backup_service.dart';
import '../../../../shared/widgets/liquid_glass_container.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/turf_header_background.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'team_management_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final teamMembers = ref.watch(teamMembersProvider);
    final isLoadingTeam = ref.watch(teamLoadingProvider);
    final displayName = currentUser.name.trim().isNotEmpty
        ? currentUser.name.trim()
        : 'ব্যবহারকারী';
    final initial = displayName.substring(0, 1);
    final subtitle = currentUser.phone.trim().isNotEmpty
        ? '${currentUser.role.labelBn} · ${currentUser.phone.trim()}'
        : currentUser.userId.trim().isNotEmpty
            ? '${currentUser.role.labelBn} · @${currentUser.userId.trim()}'
            : currentUser.role.labelBn;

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
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: const Color(0xFFE8F5E9),
                        child: Text(
                          initial,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: const TextStyle(fontSize: 12, color: Colors.white70),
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
                        child: Text(
                          currentUser.role.labelBn,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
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
                padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.lg, AppSizes.lg, 112),
                children: [
                  if (currentUser.isManagerOrAdmin) ...[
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
                          if (isLoadingTeam && teamMembers.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(AppSizes.lg),
                              child: LoadingWidget(),
                            )
                          else
                            ...teamMembers.map((m) {
                            return ListTile(
                            onTap: () => context.pushNamed(RouteNames.teamManagement),
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: const Color(0xFFE8F5E9),
                              child: Text(
                                m.name.trim().isNotEmpty
                                    ? m.name.trim().substring(0, 1)
                                    : 'U',
                                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                              ),
                            ),
                            title: Row(
                              children: [
                                Flexible(
                                  child: Text(m.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                ),
                                if (m.isBlocked) ...[
                                  const SizedBox(width: 6),
                                  const Text('(ব্লকড)',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFC62828))),
                                ],
                              ],
                            ),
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
                  ],

                  // Other Settings
                  const Text(
                    'অন্যান্য',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
                  ),
                  const SizedBox(height: AppSizes.sm),

                  if (currentUser.isManagerOrAdmin) ...[
                    _settingRow(Icons.manage_accounts_outlined, 'টিম ম্যানেজমেন্ট (ব্লক / ডিলিট / পাসওয়ার্ড)', () {
                      context.pushNamed(RouteNames.teamManagement);
                    }),
                    const SizedBox(height: 8),
                    _settingRow(Icons.schedule_rounded, AppStrings.slotPriceSettings, () {
                      context.pushNamed(RouteNames.slotPriceSettings);
                    }),
                    const SizedBox(height: 8),
                    _settingRow(Icons.backup_outlined, 'ডেটা ব্যাকআপ ও শেয়ার', () {
                      _showBackupSheet(context);
                    }),
                    const SizedBox(height: 8),
                  ],
                  _settingRow(Icons.lock_reset_rounded, 'পাসওয়ার্ড পরিবর্তন', () {
                    TeamManagementScreen.showChangePasswordDialog(
                      context,
                      ref,
                      member: currentUser,
                      isSelf: true,
                    );
                  }),
                  const SizedBox(height: 8),
                  _settingRow(
                    Icons.logout_rounded,
                    AppStrings.logout,
                    () async {
                      await ref.read(authRepositoryProvider).logout();
                      if (context.mounted) context.go('/login');
                    },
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

  void _showBackupSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl)),
      ),
      builder: (sheetCtx) {
        bool isProcessing = false;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            Future<void> runBackup({required bool share}) async {
              if (isProcessing) return;
              setSheetState(() => isProcessing = true);
              try {
                final result = await BackupService.createLocalBackup();
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (share) {
                  await BackupService.shareBackupFile(result);
                } else if (context.mounted) {
                  showDialog<void>(
                    context: context,
                    builder: (dCtx) => AlertDialog(
                      title: const Text('ব্যাকআপ সম্পন্ন হয়েছে'),
                      content: Text(
                        'মোট রেকর্ড: ${result.totalRecords}\n\nফোল্ডার:\n${result.folderPath}\n\nফাইল:\n${result.fileName}',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dCtx),
                          child: const Text('ঠিক আছে'),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(dCtx);
                            BackupService.shareBackupFile(result);
                          },
                          icon: const Icon(Icons.share_rounded, size: 18),
                          label: const Text('WhatsApp শেয়ার'),
                        ),
                      ],
                    ),
                  );
                }
              } catch (e) {
                if (ctx.mounted) {
                  setSheetState(() => isProcessing = false);
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text('ব্যাকআপ ব্যর্থ হয়েছে: $e')),
                  );
                }
              }
            }

            return Padding(
              padding: const EdgeInsets.all(AppSizes.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'ডেটা ব্যাকআপ ও শেয়ার',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'সব ডেটা তারিখসহ আলাদা "${BackupService.folderName}" ফোল্ডারে JSON ফাইল হিসেবে সেভ হবে।',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSizes.xl),
                  if (isProcessing)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSizes.lg),
                      child: LoadingWidget(),
                    )
                  else ...[
                    ElevatedButton.icon(
                      onPressed: () => runBackup(share: false),
                      icon: const Icon(Icons.save_alt_rounded),
                      label: const Text('ফোনে সেভ করুন'),
                    ),
                    const SizedBox(height: AppSizes.sm),
                    OutlinedButton.icon(
                      onPressed: () => runBackup(share: true),
                      icon: const Icon(Icons.share_rounded),
                      label: const Text('সেভ করে WhatsApp / শেয়ার করুন'),
                    ),
                  ],
                  const SizedBox(height: AppSizes.sm),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
