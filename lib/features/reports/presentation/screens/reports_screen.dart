import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/slot_period.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../shared/widgets/liquid_glass_container.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/notification_bell_button.dart';
import '../../../../shared/widgets/turf_header_background.dart';
import '../../../accounts/presentation/providers/accounts_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../booking/presentation/providers/booking_provider.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  int _tabIndex = 2; // 0: দৈনিক, 1: সাপ্তাহিক, 2: মাসিক
  late DateTime _focusedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month, 1);
  }

  void _changeMonth(int delta) {
    setState(() {
      _focusedMonth =
          DateTime(_focusedMonth.year, _focusedMonth.month + delta, 1);
    });
  }

  bool _isInSelectedRange(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);

    if (_tabIndex == 0) {
      return AppDateUtils.isSameDay(day, today);
    } else if (_tabIndex == 1) {
      final weekStart = today.subtract(const Duration(days: 6));
      return !day.isBefore(weekStart) && !day.isAfter(today);
    } else {
      return day.year == _focusedMonth.year && day.month == _focusedMonth.month;
    }
  }

  @override
  Widget build(BuildContext context) {
    final allBookings = ref.watch(allBookingsProvider);
    final allEntries = ref.watch(allAccountsEntriesProvider);
    final isLoading = ref.watch(bookingsLoadingProvider) ||
        ref.watch(accountsLoadingProvider);

    final filteredBookings =
        allBookings.where((b) => _isInSelectedRange(b.date)).toList();
    final filteredEntries =
        allEntries.where((e) => _isInSelectedRange(e.date)).toList();

    // Compute dynamic income & expense from live Firestore data
    double totalIncome = 0;
    double totalExpense = 0;

    for (final e in filteredEntries) {
      if (e.isIncome) {
        totalIncome += e.amount;
      } else {
        totalExpense += e.amount;
      }
    }

    // Include booking advances if not already recorded in accounts entries
    if (filteredEntries.isEmpty && filteredBookings.isNotEmpty) {
      for (final b in filteredBookings) {
        totalIncome += b.advance;
      }
    }

    final netProfit = totalIncome - totalExpense;

    // Compute dynamic slot utilization per period
    final now = DateTime.now();
    final daysInFocusMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final periodDaysCount =
        _tabIndex == 0 ? 1 : (_tabIndex == 1 ? 7 : daysInFocusMonth);

    final slots = ref.watch(slotsListProvider);
    double calcUtilization(SlotPeriod period) {
      final slotsInPeriod = slots.where((s) => s.period == period).length;
      final totalCapacity = slotsInPeriod * periodDaysCount;
      if (totalCapacity == 0) return 0;

      int bookedCount = 0;
      for (final b in filteredBookings) {
        final match = slots.where((s) => s.index == b.slotIndex);
        if (match.isNotEmpty && match.first.period == period) {
          bookedCount++;
        }
      }
      return (bookedCount / totalCapacity).clamp(0.0, 1.0);
    }

    final morningUtil = calcUtilization(SlotPeriod.morning);
    final middayUtil = calcUtilization(SlotPeriod.midday);
    final nightUtil = calcUtilization(SlotPeriod.night);

    // Daily income map for the focused month heatmap
    final Map<int, double> dailyIncome = {};
    for (final e in allEntries) {
      if (e.isIncome &&
          e.date.year == _focusedMonth.year &&
          e.date.month == _focusedMonth.month) {
        dailyIncome[e.date.day] = (dailyIncome[e.date.day] ?? 0) + e.amount;
      }
    }
    if (dailyIncome.isEmpty) {
      for (final b in allBookings) {
        if (b.date.year == _focusedMonth.year &&
            b.date.month == _focusedMonth.month) {
          dailyIncome[b.date.day] = (dailyIncome[b.date.day] ?? 0) + b.advance;
        }
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LiquidGlassBackground(
        child: Column(
          children: [
            // Top Lush Turf Stadium Header
            TurfHeaderBackground(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: TurfHeaderBrandTitle(
                            pageTitle: AppStrings.reports,
                          ),
                        ),
                        SizedBox(width: AppSizes.sm),
                        NotificationBellButton(),
                      ],
                    ),
                    const SizedBox(height: AppSizes.md),

                    // Tabs [দৈনিক | সাপ্তাহিক | মাসিক]
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          _tabButton(0, AppStrings.daily),
                          _tabButton(1, AppStrings.weekly),
                          _tabButton(2, AppStrings.monthly),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Scrollable Content
            Expanded(
              child: !ref.watch(currentUserProvider).hasReportsPermission
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSizes.xl),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock_outline_rounded,
                                size: 48, color: AppColors.textTertiary),
                            SizedBox(height: AppSizes.md),
                            Text(
                              'রিপোর্ট দেখার অনুমতি নেই',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'অ্যাডমিনের কাছ থেকে রিপোর্ট দেখার অনুমতি নিন।',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : isLoading
                      ? const LoadingWidget()
                      : ListView(
                          physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics()),
                          padding: const EdgeInsets.fromLTRB(
                              AppSizes.lg, AppSizes.lg, AppSizes.lg, 96),
                          children: [
                            // Month navigation
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  onPressed: () => _changeMonth(-1),
                                  icon: const Icon(Icons.chevron_left_rounded),
                                ),
                                Text(
                                  AppDateUtils.formatMonthYearBn(_focusedMonth),
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink),
                                ),
                                IconButton(
                                  onPressed: () => _changeMonth(1),
                                  icon: const Icon(Icons.chevron_right_rounded),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSizes.sm),

                            // Calendar Heatmap Grid
                            _buildHeatmapGrid(
                                daysInFocusMonth, dailyIncome, now),
                            const SizedBox(height: AppSizes.sm),

                            // Heatmap Legend (কম -> বেশি)
                            Row(
                              children: [
                                const Text('কম',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary)),
                                const SizedBox(width: 8),
                                _legendBox(const Color(0xFFFDF0F3)),
                                const SizedBox(width: 4),
                                _legendBox(const Color(0xFFFAD1DC)),
                                const SizedBox(width: 4),
                                _legendBox(AppColors.primaryAccent),
                                const SizedBox(width: 4),
                                _legendBox(AppColors.primary),
                                const SizedBox(width: 8),
                                const Text('বেশি',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary)),
                              ],
                            ),
                            const SizedBox(height: AppSizes.lg),

                            // Total Summary Cards
                            Row(
                              children: [
                                _summaryCard(AppStrings.totalIncome,
                                    totalIncome, AppColors.primary),
                                const SizedBox(width: AppSizes.sm),
                                _summaryCard(AppStrings.totalExpense,
                                    totalExpense, const Color(0xFFC62828)),
                                const SizedBox(width: AppSizes.sm),
                                _summaryCard(AppStrings.netProfitLabel,
                                    netProfit, AppColors.primaryDark),
                              ],
                            ),
                            const SizedBox(height: AppSizes.lg),

                            // Slot Utilization Card
                            Container(
                              padding: const EdgeInsets.all(AppSizes.lg),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusLg),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    AppStrings.slotUtilization,
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink),
                                  ),
                                  const SizedBox(height: AppSizes.md),
                                  _utilizationRow(
                                      AppStrings.morning,
                                      morningUtil,
                                      '${(morningUtil * 100).round()}%'),
                                  const SizedBox(height: 10),
                                  _utilizationRow(AppStrings.midday, middayUtil,
                                      '${(middayUtil * 100).round()}%'),
                                  const SizedBox(height: 10),
                                  _utilizationRow(AppStrings.night, nightUtil,
                                      '${(nightUtil * 100).round()}%'),
                                ],
                              ),
                            ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(int index, String label) {
    final isSelected = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isSelected ? AppColors.primary : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _legendBox(Color color) {
    return Container(
      width: 20,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  String _formatCompactAmount(double amount) {
    if (amount <= 0) return '0';
    if (amount >= 1000) {
      final k = amount / 1000;
      return '${k.toStringAsFixed(k.truncateToDouble() == k ? 0 : 1)}k';
    }
    return amount.toStringAsFixed(0);
  }

  Widget _buildHeatmapGrid(
      int daysInMonth, Map<int, double> dailyIncome, DateTime now) {
    const days = ['রবি', 'সোম', 'মঙ্গল', 'বুধ', 'বৃহ', 'শুক্র', 'শনি'];

    return Column(
      children: [
        Row(
          children: days.map((d) {
            return Expanded(
              child: Center(
                child: Text(
                  d,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
            childAspectRatio: 0.82,
          ),
          itemCount: daysInMonth,
          itemBuilder: (context, i) {
            final dayNum = i + 1;
            final amount = dailyIncome[dayNum] ?? 0;
            final valLabel = _formatCompactAmount(amount);
            final numValK = amount / 1000;

            Color bgColor = const Color(0xFFFDF0F3);
            if (numValK > 9) {
              bgColor = AppColors.primary;
            } else if (numValK > 6) {
              bgColor = AppColors.primaryLight;
            } else if (numValK > 4) {
              bgColor = AppColors.primaryAccent;
            } else if (amount > 0) {
              bgColor = const Color(0xFFFAD1DC);
            }
            final isLight = numValK > 6;
            final isToday = now.year == _focusedMonth.year &&
                now.month == _focusedMonth.month &&
                now.day == dayNum;

            return Container(
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                border: isToday
                    ? Border.all(color: AppColors.primaryBlue, width: 2)
                    : null,
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNum',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          color: isLight ? Colors.white : AppColors.ink,
                        ),
                      ),
                      Text(
                        valLabel,
                        style: TextStyle(
                          fontSize: 9,
                          height: 1.1,
                          color: isLight
                              ? Colors.white70
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _summaryCard(String title, double amount, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                CurrencyFormatter.format(amount),
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _utilizationRow(String period, double progress, String percentLabel) {
    return Row(
      children: [
        SizedBox(
          width: 45,
          child: Text(
            period,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.ink),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            child: Container(
              height: 8,
              color: AppColors.background,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: AppColors.greenGradient,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 36,
          child: Text(
            percentLabel,
            textAlign: TextAlign.right,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.ink),
          ),
        ),
      ],
    );
  }
}
