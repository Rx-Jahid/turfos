import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../data/models/notification_model.dart';
import '../providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  int _selectedTab = 0; // 0: সব, 1: কল, 2: পেমেন্ট, 3: অন্যান্য

  List<NotificationItemModel> _filterNotifications(
    List<NotificationItemModel> items,
  ) {
    switch (_selectedTab) {
      case 1:
        return items.where((n) => n.category == 'calls').toList();
      case 2:
        return items.where((n) => n.category == 'payments').toList();
      case 3:
        return items.where((n) => n.category == 'other').toList();
      default:
        return items;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'calls':
        return Icons.phone_outlined;
      case 'payments':
        return Icons.credit_card_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  void _handleDelete(NotificationItemModel item) {
    if (!item.canDelete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'শুধুমাত্র দেখা হয়েছে বা অ্যাকশন নেওয়া নোটিফিকেশন ডিলিট করা যাবে',
          ),
        ),
      );
      return;
    }
    final deleted =
        ref.read(notificationsProvider.notifier).deleteNotification(item.id);
    if (deleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('নোটিফিকেশন ডিলিট করা হয়েছে')),
      );
    }
  }

  void _sendTestNotification() {
    final now = DateTime.now();
    final id = 'notif_${now.millisecondsSinceEpoch}';
    final item = NotificationItemModel(
      id: id,
      title: 'রিমাইন্ডার টেস্ট — স্লট ০৬:০০ PM',
      body: '৩০ মিনিট পর খেলা শুরু হবে! স্টাফ ও ম্যানেজার রিমাইন্ডার সক্রিয় আছে।',
      time: DateFormat('hh:mm a').format(now),
      actionLabel: 'অ্যাকশন নিন',
      category: 'other',
      createdAt: now,
    );
    ref.read(notificationsProvider.notifier).addNotification(item);
    NotificationService.showInstantNotification(
      title: item.title,
      body: item.body,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('টেস্ট নোটিফিকেশন পাঠানো হয়েছে!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allNotifications = ref.watch(notificationsProvider);
    final isLoading = ref.watch(notificationsLoadingProvider);
    final filtered = _filterNotifications(allNotifications);
    final unreadCount =
        allNotifications.where((n) => !n.isSeen && !n.isActionTaken).length;
    final deletableCount = allNotifications.where((n) => n.canDelete).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(AppStrings.notifications),
              const SizedBox(width: 8),
              Text(
                unreadCount > 0 ? '$unreadCountটি নতুন' : 'সব পড়া হয়েছে',
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        foregroundColor: Colors.white,
        actions: [
          if (deletableCount > 0)
            IconButton(
              tooltip: 'দেখা হয়েছে ও অ্যাকশন নেওয়াগুলো ডিলিট করুন',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () {
                final count = ref
                    .read(notificationsProvider.notifier)
                    .deleteAllDeletable();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$countটি নোটিফিকেশন ডিলিট করা হয়েছে'),
                  ),
                );
              },
            ),
          IconButton(
            tooltip: 'টেস্ট নোটিফিকেশন',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: _sendTestNotification,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs
          Container(
            decoration: const BoxDecoration(gradient: AppColors.headerGradient),
            padding: const EdgeInsets.fromLTRB(
              AppSizes.lg,
              0,
              AppSizes.lg,
              AppSizes.md,
            ),
            child: Row(
              children: [
                _tabChip(0, 'সব'),
                const SizedBox(width: 8),
                _tabChip(1, 'কল'),
                const SizedBox(width: 8),
                _tabChip(2, 'পেমেন্ট'),
                const SizedBox(width: 8),
                _tabChip(3, 'অন্যান্য'),
              ],
            ),
          ),

          // Notification Cards List
          Expanded(
            child: isLoading
                ? const LoadingWidget()
                : filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSizes.xl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.notifications_none_rounded,
                                size: 52,
                                color: AppColors.textTertiary.withOpacity(0.5),
                              ),
                              const SizedBox(height: AppSizes.md),
                              const Text(
                                'কোনো নোটিফিকেশন নেই',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'নতুন নোটিফিকেশন এলে এখানে দেখা যাবে।\nদেখা হয়েছে বা অ্যাকশন নেওয়ার পর ডিলিট করতে পারবেন।',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(AppSizes.lg),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) =>
                            _notificationCard(filtered[index]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _tabChip(int index, String label) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? AppColors.primary : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _notificationCard(NotificationItemModel item) {
    final notifier = ref.read(notificationsProvider.notifier);
    final isUnread = !item.isSeen && !item.isActionTaken;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: isUnread
            ? AppColors.surface
            : AppColors.surface.withOpacity(0.85),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: isUnread
              ? AppColors.primary.withOpacity(0.45)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0FE),
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Icon(
                  _categoryIcon(item.category),
                  size: 18,
                  color: const Color(0xFF1967D2),
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Row(
                  children: [
                    if (isUnread) ...[
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                item.time,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.body,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          if (item.isSeen || item.isActionTaken) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (item.isSeen)
                  _statusBadge(
                    'দেখা হয়েছে',
                    Icons.visibility_outlined,
                    AppColors.primary,
                  ),
                if (item.isActionTaken)
                  _statusBadge(
                    'অ্যাকশন নেওয়া হয়েছে',
                    Icons.check_circle_outline_rounded,
                    const Color(0xFF1967D2),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              if (!item.isActionTaken)
                ElevatedButton(
                  onPressed: () {
                    notifier.markActionTaken(item.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('অ্যাকশন সম্পন্ন হিসেবে মার্ক করা হয়েছে'),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(60, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: Text(
                    item.actionLabel,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              if (!item.isActionTaken && !item.isSeen) const SizedBox(width: 8),
              if (!item.isSeen)
                OutlinedButton.icon(
                  onPressed: () => notifier.markAsSeen(item.id),
                  icon: const Icon(Icons.visibility_outlined, size: 15),
                  label: const Text(
                    'দেখা হয়েছে',
                    style: TextStyle(fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(60, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
              const Spacer(),
              IconButton(
                tooltip: item.canDelete
                    ? 'ডিলিট করুন'
                    : 'ডিলিট করতে আগে দেখা হয়েছে বা অ্যাকশন মার্ক করুন',
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: item.canDelete
                      ? AppColors.danger
                      : AppColors.textTertiary.withOpacity(0.4),
                ),
                onPressed: () => _handleDelete(item),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
