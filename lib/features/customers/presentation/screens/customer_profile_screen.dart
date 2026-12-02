import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../providers/customer_provider.dart';

class CustomerProfileScreen extends ConsumerWidget {
  final String customerId;

  const CustomerProfileScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(customerRepositoryProvider).getById(customerId) ??
        ref.watch(customersListProvider).first;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.customerProfile),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Profile Top Header
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(AppSizes.lg, 0, AppSizes.lg, AppSizes.lg),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: const Color(0xFFE8F5E9),
                  child: Text(
                    customer.name.substring(0, 1),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${customer.phone} · নিয়মিত · র‍্যাংক #${customer.rank}',
                        style: const TextStyle(fontSize: 13, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSizes.lg),
              children: [
                // 4 Stat Cards in 2x2 grid
                Row(
                  children: [
                    _statCard(AppStrings.totalBookings, '${customer.totalBookings}', '২০২৬ সালে'),
                    const SizedBox(width: AppSizes.md),
                    _statCard(AppStrings.totalPaid, CurrencyFormatter.format(customer.totalPaid), 'গড় ৳২,৫৬২'),
                  ],
                ),
                const SizedBox(height: AppSizes.md),
                Row(
                  children: [
                    _statCard(
                      AppStrings.totalDiscount,
                      CurrencyFormatter.format(customer.totalDiscount),
                      '${customer.discountBookingsCount}টি বুকিংয়ে ছাড় পেয়েছে',
                      valueColor: const Color(0xFFC62828),
                    ),
                    const SizedBox(width: AppSizes.md),
                    _statCard(
                      AppStrings.due,
                      CurrencyFormatter.format(customer.due),
                      '১টি বুকিং',
                      valueColor: const Color(0xFF8A5300),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.lg),

                // Free Slot Target Progress Card (Page 5)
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            AppStrings.freeSlotTarget,
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink),
                          ),
                          Text(
                            '${customer.totalBookings} / 30',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                        child: LinearProgressIndicator(
                          value: (customer.totalBookings / 30).clamp(0.0, 1.0),
                          backgroundColor: AppColors.background,
                          color: AppColors.primary,
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.lg),

                // Booking History Title
                const Text(
                  AppStrings.bookingHistory,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
                const SizedBox(height: AppSizes.sm),

                // Booking History Cards (Page 5)
                _historyCard(
                  date: '22 Nov · 06:00 AM',
                  slotPrice: 2500,
                  discountText: '10% ছাড় (−৳250)',
                  paidAmount: 2250,
                  statusLabel: 'পরিশোধ',
                  statusColor: AppColors.paidFg,
                ),
                _historyCard(
                  date: '18 Nov · 09:00 PM',
                  slotPrice: 3000,
                  discountText: 'কোনো ছাড় নেই',
                  paidAmount: 3000,
                  statusLabel: 'পরিশোধ',
                  statusColor: AppColors.paidFg,
                ),
                _historyCard(
                  date: '12 Nov · 07:30 PM',
                  slotPrice: 3000,
                  discountText: '৳200 ছাড় · বাকি ৳1,300',
                  paidAmount: 1500,
                  statusLabel: 'অগ্রিম',
                  statusColor: AppColors.advanceFg,
                ),
              ],
            ),
          ),

          // Bottom Buttons [নতুন বুকিং | ফ্রি স্লট দিন] (Page 5)
          Container(
            padding: const EdgeInsets.all(AppSizes.lg),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.pushNamed(RouteNames.bookingForm),
                    child: const Text(AppStrings.newBooking),
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.pushNamed(
                      RouteNames.giveReward,
                      extra: {'customerName': customer.name, 'rank': customer.rank, 'bookings': customer.totalBookings},
                    ),
                    child: const Text(AppStrings.giveFreeSlot),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, String subtitle, {Color? valueColor}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: valueColor ?? AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }

  Widget _historyCard({
    required String date,
    required double slotPrice,
    required String discountText,
    required double paidAmount,
    required String statusLabel,
    required Color statusColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(date, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink)),
              const SizedBox(height: 2),
              Text('স্লট ${CurrencyFormatter.format(slotPrice)}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              Text(discountText, style: const TextStyle(fontSize: 11, color: Color(0xFFC62828))),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('দিয়েছে', style: TextStyle(fontSize: 11, color: AppColors.textTertiary)),
              Text(
                CurrencyFormatter.format(paidAmount),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
