import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/route_names.dart';

class PendingTasksDialog extends StatelessWidget {
  const PendingTasksDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => const PendingTasksDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusXl)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with Close
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1D6),
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  ),
                  child: const Icon(Icons.notifications_active_outlined, color: Color(0xFF8A4B00), size: 26),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: AppColors.textTertiary),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.md),
            const Text(
              '৩টি কাজ বাকি আছে',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
            ),
            const SizedBox(height: 2),
            const Text(
              AppStrings.pendingNotice,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSizes.lg),

            // Task items
            _taskItem(
              icon: Icons.phone_outlined,
              title: 'সাব্বির আহমেদ',
              subtitle: '১ ঘণ্টা পর খেলা শুরু',
              actionLabel: 'কল',
              onAction: () {},
            ),
            const SizedBox(height: AppSizes.sm),
            _taskItem(
              icon: Icons.credit_card_outlined,
              title: 'তানভীর রহমান',
              subtitle: 'বাকি ৳১,৩০০',
              actionLabel: 'রিমাইন্ড',
              onAction: () {},
            ),
            const SizedBox(height: AppSizes.sm),
            _taskItem(
              icon: Icons.access_time_rounded,
              title: 'তানভীর · 10:30 AM',
              subtitle: 'হোল্ড শেষ হচ্ছে',
              actionLabel: 'কনফার্ম',
              onAction: () {},
            ),

            const SizedBox(height: AppSizes.xl),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                context.pushNamed(RouteNames.notifications);
              },
              child: const Text(AppStrings.seeAllNotifications),
            ),
            const SizedBox(height: AppSizes.sm),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                AppStrings.remindLater,
                style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'কাজ শেষ না হলে অ্যাপ খুললেই আবার দেখাবে',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: AppColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _taskItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: onAction,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(64, 34),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              side: const BorderSide(color: AppColors.primary),
            ),
            child: Text(actionLabel, style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
