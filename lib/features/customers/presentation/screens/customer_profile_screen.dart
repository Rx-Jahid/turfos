import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/booking_status.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/services/phone_service.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../booking/presentation/providers/booking_provider.dart';
import '../../data/models/customer_model.dart';
import '../../data/repositories/customer_repository.dart';
import '../providers/customer_provider.dart';

class CustomerProfileScreen extends ConsumerWidget {
  final String customerId;

  const CustomerProfileScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(customersListProvider);
    CustomerModel? customer;
    for (final c in customers) {
      if (c.id == customerId) {
        customer = c;
        break;
      }
    }
    customer ??= ref.watch(customerRepositoryProvider).getById(customerId);
    customer ??= customers.isNotEmpty ? customers.first : null;

    if (customer == null) {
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
        body: const Center(
          child: Text(
            'গ্রাহকের তথ্য পাওয়া যায়নি',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    final currentCustomer = customer;
    final normPhone = CustomerRepository.normalizePhone(currentCustomer.phone);
    final allBookings = ref.watch(allBookingsProvider);
    final customerBookings = allBookings.where((b) {
      if (b.status == BookingStatus.free) return false;
      final bPhone = CustomerRepository.normalizePhone(b.customerPhone);
      if (normPhone.isNotEmpty && bPhone.isNotEmpty) {
        return bPhone == normPhone;
      }
      return b.customerName.trim().toLowerCase() ==
          currentCustomer.name.trim().toLowerCase();
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final dueCount = customerBookings.where((b) => b.due > 0).length;
    final avgPaid = currentCustomer.totalBookings > 0
        ? currentCustomer.totalPaid / currentCustomer.totalBookings
        : 0.0;
    final initial = currentCustomer.name.trim().isNotEmpty
        ? currentCustomer.name.trim().substring(0, 1)
        : '?';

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
            padding: const EdgeInsets.fromLTRB(
                AppSizes.lg, 0, AppSizes.lg, AppSizes.lg),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: const Color(0xFFE8F5E9),
                  child: Text(
                    initial,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary),
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentCustomer.name,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${currentCustomer.phone.isNotEmpty ? currentCustomer.phone : 'নম্বর নেই'} · ${currentCustomer.isRegular ? 'নিয়মিত' : 'নতুন'} · র‍্যাংক #${currentCustomer.rank}',
                        style: const TextStyle(
                            fontSize: 13, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                if (currentCustomer.phone.trim().isNotEmpty) ...[
                  IconButton(
                    tooltip: 'কল করুন',
                    onPressed: () => PhoneService.callNumber(
                      context,
                      currentCustomer.phone,
                      customerName: currentCustomer.name,
                    ),
                    icon: const Icon(Icons.phone_rounded, color: Colors.white),
                  ),
                  IconButton(
                    tooltip: 'মেসেজ পাঠান',
                    onPressed: () => PhoneService.sendSms(
                      context,
                      currentCustomer.phone,
                    ),
                    icon:
                        const Icon(Icons.message_rounded, color: Colors.white),
                  ),
                ],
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
                    _statCard(
                      AppStrings.totalBookings,
                      '${currentCustomer.totalBookings}',
                      'মোট বুকিং',
                    ),
                    const SizedBox(width: AppSizes.md),
                    _statCard(
                      AppStrings.totalPaid,
                      CurrencyFormatter.format(currentCustomer.totalPaid),
                      'গড় ${CurrencyFormatter.format(avgPaid)}',
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.md),
                Row(
                  children: [
                    _statCard(
                      AppStrings.totalDiscount,
                      CurrencyFormatter.format(currentCustomer.totalDiscount),
                      '${currentCustomer.discountBookingsCount}টি বুকিংয়ে ছাড় পেয়েছে',
                      valueColor: const Color(0xFFC62828),
                    ),
                    const SizedBox(width: AppSizes.md),
                    _statCard(
                      AppStrings.due,
                      CurrencyFormatter.format(currentCustomer.due),
                      '$dueCountটি বুকিং',
                      valueColor: const Color(0xFF8A5300),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.lg),

                // Free Slot Target Progress Card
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
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink),
                          ),
                          Text(
                            '${currentCustomer.totalBookings} / 30',
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusFull),
                        child: LinearProgressIndicator(
                          value: (currentCustomer.totalBookings / 30)
                              .clamp(0.0, 1.0),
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
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink),
                ),
                const SizedBox(height: AppSizes.sm),

                if (customerBookings.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(AppSizes.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Center(
                      child: Text(
                        'এখনো কোনো বুকিং ইতিহাস নেই',
                        style: TextStyle(
                            fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else
                  ...customerBookings.map((b) {
                    final discountLabel = b.discountAmount > 0
                        ? '${CurrencyFormatter.format(b.discountAmount)} ছাড়${b.due > 0 ? ' · বাকি ${CurrencyFormatter.format(b.due)}' : ''}'
                        : (b.due > 0
                            ? 'বাকি ${CurrencyFormatter.format(b.due)}'
                            : 'কোনো ছাড় নেই');
                    final statusColor = b.status == BookingStatus.paid
                        ? AppColors.paidFg
                        : (b.status == BookingStatus.advance
                            ? AppColors.advanceFg
                            : AppColors.textSecondary);
                    return _historyCard(
                      date:
                          '${DateFormat('dd MMM yyyy').format(b.date)} · ${b.startTime}',
                      slotPrice: b.slotPrice,
                      discountText: discountLabel,
                      paidAmount: b.advance,
                      statusLabel: b.status.label,
                      statusColor: statusColor,
                    );
                  }),
              ],
            ),
          ),

          // Bottom Buttons [নতুন বুকিং | ফ্রি স্লট দিন]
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
                    onPressed: () => context.pushNamed(
                      RouteNames.bookingForm,
                      extra: {
                        'customerName': currentCustomer.name,
                        'customerPhone': currentCustomer.phone,
                      },
                    ),
                    child: const Text(AppStrings.newBooking),
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.pushNamed(
                      RouteNames.giveReward,
                      extra: {
                        'customerName': currentCustomer.name,
                        'rank': currentCustomer.rank,
                        'bookings': currentCustomer.totalBookings,
                      },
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

  Widget _statCard(String title, String value, String subtitle,
      {Color? valueColor}) {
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
            Text(title,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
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
            Text(subtitle,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textTertiary)),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
                const SizedBox(height: 2),
                Text('স্লট ${CurrencyFormatter.format(slotPrice)}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
                Text(discountText,
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFFC62828))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('দিয়েছে',
                  style:
                      TextStyle(fontSize: 11, color: AppColors.textTertiary)),
              Text(
                CurrencyFormatter.format(paidAmount),
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink),
              ),
              const SizedBox(height: 2),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: statusColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
