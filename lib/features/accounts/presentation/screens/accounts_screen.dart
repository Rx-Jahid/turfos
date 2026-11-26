import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../shared/widgets/liquid_glass_container.dart';
import '../../../../shared/widgets/turf_header_background.dart';
import '../../../booking/presentation/providers/booking_provider.dart';
import '../../../booking/presentation/widgets/day_strip.dart';
import '../providers/accounts_provider.dart';
import '../widgets/add_entry_bottom_sheet.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final entries = ref.watch(accountsEntriesProvider);

    final incomeEntries = entries.where((e) => e.isIncome).toList();
    final expenseEntries = entries.where((e) => !e.isIncome).toList();

    final totalIncome = incomeEntries.fold<double>(0, (sum, e) => sum + e.amount);
    final totalExpense = expenseEntries.fold<double>(0, (sum, e) => sum + e.amount);
    final netProfit = totalIncome - totalExpense;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LiquidGlassBackground(
        child: Column(
          children: [
          // Top Lush Turf Stadium Header
          TurfHeaderBackground(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.md, AppSizes.lg, AppSizes.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Title & Action Buttons
                        Row(
                          children: [
                            const Expanded(
                              child: TurfHeaderBrandTitle(
                                pageTitle: AppStrings.dailyAccounts,
                              ),
                            ),
                            const SizedBox(width: AppSizes.sm),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Quick View Reports Button
                                GestureDetector(
                                  onTap: () => context.go('/reports'),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.18),
                                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.bar_chart_rounded, color: Colors.white, size: 16),
                                        SizedBox(width: 4),
                                        Text(
                                          'রিপোর্ট',
                                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSizes.sm),
                                // Notifications bell
                                GestureDetector(
                                  onTap: () => context.pushNamed(RouteNames.notifications),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.15),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
                                      ),
                                      Positioned(
                                        right: -2,
                                        top: -2,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFE53935),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Text(
                                            '6',
                                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),

                        // Month + 'আজ' (if past day selected) + 'তারিখ বাছাই' button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      AppDateUtils.formatMonthYearBn(selectedDate),
                                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Colors.white),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (!AppDateUtils.isToday(selectedDate)) ...[
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () {
                                        final now = DateTime.now();
                                        ref.read(selectedDateProvider.notifier).state = now;
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Text(
                                          'আজ',
                                          style: TextStyle(
                                            color: AppColors.primary,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => context.pushNamed(RouteNames.datePicker),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.calendar_month_outlined, color: Colors.white, size: 15),
                                    SizedBox(width: 4),
                                    Text(
                                      AppStrings.selectDate,
                                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.sm),

                        // Day Strip with < and > arrows (আগের ও পরের দিনের হিসাব দেখতে)
                        DayStrip(
                          selectedDate: selectedDate,
                          onDateSelected: (date) {
                            ref.read(selectedDateProvider.notifier).state = date;
                          },
                        ),
                        const SizedBox(height: AppSizes.md),

                        // 3 Stat Cards in row
                        Row(
                          children: [
                            _headerStatCard('আয়', totalIncome, Colors.white),
                            const SizedBox(width: AppSizes.sm),
                            _headerStatCard('খরচ', totalExpense, Colors.white),
                            const SizedBox(width: AppSizes.sm),
                            _headerStatCard('নিট লাভ', netProfit, Colors.white, isHighlighted: true),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),

            // Main Lists
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.lg, AppSizes.lg, 96),
                children: [
                  // Full Reports & Analytics Banner Card
                  GestureDetector(
                    onTap: () => context.go('/reports'),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: AppSizes.md),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: AppColors.headerGradient,
                        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.analytics_rounded, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'পূর্ণাঙ্গ রিপোর্ট ও অ্যানালিটিক্স',
                                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'দৈনিক, সাপ্তাহিক, মাসিক লাভ-ক্ষতি ও হিটম্যাপ দেখুন',
                                  style: TextStyle(color: Colors.white70, fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 14),
                        ],
                      ),
                    ),
                  ),

                  // Income Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.arrow_circle_down_rounded, color: AppColors.paidFg, size: 20),
                          const SizedBox(width: 6),
                          const Text(
                            AppStrings.income,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.paidBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${incomeEntries.length}',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.paidFg),
                            ),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: () => AddEntryBottomSheet.show(context, isIncomeInitial: true),
                        icon: const Icon(Icons.add, size: 18, color: AppColors.primary),
                        label: const Text(
                          AppStrings.addIncome,
                          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.xs),
                  if (incomeEntries.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(AppSizes.md),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Center(
                        child: Text(
                          'এই তারিখে কোনো আয়ের এন্ট্রি নেই',
                          style: TextStyle(fontSize: 12.5, color: AppColors.textTertiary),
                        ),
                      ),
                    )
                  else
                    ...incomeEntries.map((e) => _entryCard(e, isIncome: true)),

                  const SizedBox(height: AppSizes.lg),

                  // Expense Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.arrow_circle_up_rounded, color: Color(0xFFC62828), size: 20),
                          const SizedBox(width: 6),
                          const Text(
                            AppStrings.expense,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${expenseEntries.length}',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFC62828)),
                            ),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: () => AddEntryBottomSheet.show(context, isIncomeInitial: false),
                        icon: const Icon(Icons.add, size: 18, color: Color(0xFFC62828)),
                        label: const Text(
                          AppStrings.addExpense,
                          style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFC62828)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.xs),
                  if (expenseEntries.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(AppSizes.md),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Center(
                        child: Text(
                          'এই তারিখে কোনো খরচের এন্ট্রি নেই',
                          style: TextStyle(fontSize: 12.5, color: AppColors.textTertiary),
                        ),
                      ),
                    )
                  else
                    ...expenseEntries.map((e) => _entryCard(e, isIncome: false)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerStatCard(String label, double amount, Color color, {bool isHighlighted = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: isHighlighted ? Colors.white : Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHighlighted ? Colors.white : Colors.white.withOpacity(0.3),
            width: 1.2,
          ),
          boxShadow: isHighlighted
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.14),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isHighlighted ? AppColors.textSecondary : Colors.white70,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                CurrencyFormatter.format(amount),
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: isHighlighted ? AppColors.primary : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _entryCard(dynamic entry, {required bool isIncome}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isIncome ? AppColors.paidBorder.withOpacity(0.8) : const Color(0xFFFECACA),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isIncome ? AppColors.paidFg : const Color(0xFFDC2626)).withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Indicator circle
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: isIncome ? AppColors.paidBg : const Color(0xFFFEE2E2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              size: 13,
              color: isIncome ? AppColors.paidFg : const Color(0xFFDC2626),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              entry.description,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink),
            ),
          ),
          if (entry.statusLabel != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: (entry.statusLabel == 'পরিশোধ' || entry.statusLabel == 'Paid')
                    ? AppColors.paidBg
                    : ((entry.statusLabel == 'অগ্রিম' || entry.statusLabel == 'Advance')
                        ? AppColors.advanceBg
                        : const Color(0xFFE0F2FE)),
                borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                border: Border.all(
                  color: (entry.statusLabel == 'পরিশোধ' || entry.statusLabel == 'Paid')
                      ? AppColors.paidBorder
                      : ((entry.statusLabel == 'অগ্রিম' || entry.statusLabel == 'Advance')
                          ? AppColors.advanceBorder
                          : const Color(0xFFBAE6FD)),
                  width: 0.8,
                ),
              ),
              child: Text(
                entry.statusLabel!,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: (entry.statusLabel == 'পরিশোধ' || entry.statusLabel == 'Paid')
                      ? AppColors.paidFg
                      : ((entry.statusLabel == 'অগ্রিম' || entry.statusLabel == 'Advance')
                          ? AppColors.advanceFg
                          : const Color(0xFF0284C7)),
                ),
              ),
            ),
            const SizedBox(width: AppSizes.sm),
          ],
          Text(
            '${isIncome ? '+' : '−'}${CurrencyFormatter.format(entry.amount)}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: isIncome ? AppColors.paidFg : const Color(0xFFDC2626),
            ),
          ),
        ],
      ),
    );
  }
}
