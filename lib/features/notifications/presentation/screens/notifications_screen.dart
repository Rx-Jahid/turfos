import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _selectedTab = 0; // 0: সব, 1: কল, 2: পেমেন্ট, 3: অন্যান্য

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Row(
          children: [
            Text(AppStrings.notifications),
            SizedBox(width: 8),
            Text(
              '৬টি নতুন',
              style: TextStyle(fontSize: 13, color: Colors.white70, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filter Tabs (Page 7)
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(AppSizes.lg, 0, AppSizes.lg, AppSizes.md),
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

          // Notification Cards List (Page 7)
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSizes.lg),
              children: [
                const Text('আজ', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                const SizedBox(height: AppSizes.sm),

                _notificationCard(
                  icon: Icons.phone_outlined,
                  title: 'ম্যাচের দিন: কল করুন',
                  time: 'সকাল ৫:০০',
                  body: 'রাকিব হোসেন · 06:00 AM স্লট লক। কল করে কনফার্ম করুন।',
                  actions: [
                    _actionButton('কল করুন', () {}),
                  ],
                ),
                _notificationCard(
                  icon: Icons.access_time_rounded,
                  title: '১ ঘণ্টা পর খেলা শুরু',
                  time: 'সকাল ৬:৩০',
                  body: 'সাব্বির আহমেদ · 07:30 AM। যোগাযোগ করুন।',
                  actions: [
                    _actionButton('মেসেজ', () {}, isOutlined: true),
                    const SizedBox(width: 8),
                    _actionButton('কল', () {}),
                  ],
                ),
                _notificationCard(
                  icon: Icons.credit_card_outlined,
                  title: 'বাকি টাকা',
                  time: 'সকাল ৯:০০',
                  body: 'তানভীর রহমান · রাত ৯টার বুকিংয়ে বাকি ৳1,300।',
                  actions: [
                    _actionButton('রিমাইন্ড করুন', () {}),
                  ],
                ),
                _notificationCard(
                  icon: Icons.access_time_rounded,
                  title: 'হোল্ড শেষ হচ্ছে',
                  time: 'সকাল ৯:৩০',
                  body: 'তানভীর · 10:30 AM স্লট ৩০ মিনিটে ছেড়ে দেওয়া হবে।',
                  actions: [
                    _actionButton('কনফার্ম', () {}),
                    const SizedBox(width: 8),
                    _actionButton('ছেড়ে দিন', () {}, isOutlined: true),
                  ],
                ),
                _notificationCard(
                  icon: Icons.event_available_outlined,
                  title: 'স্লট ফাঁকা',
                  time: 'দুপুর ২:০০',
                  body: 'আজ 10:30 PM – 12:00 AM এখনো বুক হয়নি।',
                  actions: [
                    _actionButton('বুক করুন', () {}),
                  ],
                ),
                _notificationCard(
                  icon: Icons.card_giftcard_outlined,
                  title: 'ফ্রি স্লটের কাছাকাছি',
                  time: 'দুপুর ২:৩০',
                  body: 'রাকিব হোসেন ২৪/৩০ বুকিংয়ে পৌঁছেছে।',
                  actions: [
                    _actionButton('প্রোফাইল দেখুন', () {}),
                  ],
                ),
              ],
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

  Widget _notificationCard({
    required IconData icon,
    required String title,
    required String time,
    required String body,
    required List<Widget> actions,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border),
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
                child: Icon(icon, size: 18, color: const Color(0xFF1967D2)),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
              ),
              Text(time, style: const TextStyle(fontSize: 11, color: AppColors.textTertiary)),
            ],
          ),
          const SizedBox(height: 8),
          Text(body, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          Row(children: actions),
        ],
      ),
    );
  }

  Widget _actionButton(String label, VoidCallback onTap, {bool isOutlined = false}) {
    if (isOutlined) {
      return OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(60, 32),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      );
    }
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(60, 32),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}
