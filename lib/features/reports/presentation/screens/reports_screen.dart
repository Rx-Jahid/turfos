import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/booking_status.dart';
import '../../../../core/enums/slot_period.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../shared/widgets/liquid_glass_container.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/notification_bell_button.dart';
import '../../../../shared/widgets/turf_header_background.dart';
import '../../../accounts/data/models/expense_model.dart';
import '../../../accounts/presentation/providers/accounts_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../booking/data/models/booking_model.dart';
import '../../../booking/presentation/providers/booking_provider.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  int _tabIndex = 2; // 0: দৈনিক, 1: সাপ্তাহিক, 2: মাসিক, 3: বার্ষিক
  late DateTime _selectedDate;
  late DateTime _focusedMonth;
  late int _focusedYear;

  static const _bnMonthsShort = [
    'জানু',
    'ফেব্রু',
    'মার্চ',
    'এপ্রিল',
    'মে',
    'জুন',
    'জুলাই',
    'আগস্ট',
    'সেপ্টে',
    'অক্টো',
    'নভে',
    'ডিসে',
  ];

  @override
  void initState() {
    super.initState();
    final initial = ref.read(selectedDateProvider);
    _selectedDate = DateTime(initial.year, initial.month, initial.day);
    _focusedMonth = DateTime(initial.year, initial.month, 1);
    _focusedYear = initial.year;
  }

  void _syncToDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    setState(() {
      _selectedDate = normalized;
      _focusedMonth = DateTime(normalized.year, normalized.month, 1);
      _focusedYear = normalized.year;
    });
  }

  void _changeDay(int delta) {
    final next = _selectedDate.add(Duration(days: delta));
    _syncToDate(next);
    ref.read(selectedDateProvider.notifier).state = next;
  }

  void _changeWeek(int delta) {
    final next = _selectedDate.add(Duration(days: delta * 7));
    _syncToDate(next);
    ref.read(selectedDateProvider.notifier).state = next;
  }

  void _changeMonth(int delta) {
    setState(() {
      _focusedMonth =
          DateTime(_focusedMonth.year, _focusedMonth.month + delta, 1);
      _focusedYear = _focusedMonth.year;
      _selectedDate = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    });
  }

  void _changeYear(int delta) {
    setState(() {
      _focusedYear += delta;
      _focusedMonth = DateTime(_focusedYear, _focusedMonth.month, 1);
      _selectedDate = DateTime(_focusedYear, _selectedDate.month, 1);
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2032),
    );
    if (picked != null) {
      _syncToDate(picked);
      ref.read(selectedDateProvider.notifier).state = picked;
    }
  }

  Future<void> _pickYear() async {
    final currentYear = DateTime.now().year;
    final years = List.generate(10, (i) => currentYear - 4 + i);
    final selected = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('বছর নির্বাচন করুন'),
        content: SizedBox(
          width: 260,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: years.map((y) {
              final isSelected = y == _focusedYear;
              return ChoiceChip(
                label: Text('$y'),
                selected: isSelected,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.ink,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => Navigator.pop(ctx, y),
              );
            }).toList(),
          ),
        ),
      ),
    );
    if (selected != null) {
      setState(() {
        _focusedYear = selected;
        _focusedMonth = DateTime(_focusedYear, _focusedMonth.month, 1);
        _selectedDate = DateTime(_focusedYear, _selectedDate.month, 1);
      });
    }
  }

  bool _isInSelectedRange(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    if (_tabIndex == 0) {
      return AppDateUtils.isSameDay(day, _selectedDate);
    } else if (_tabIndex == 1) {
      final weekStart = _selectedDate.subtract(const Duration(days: 6));
      return !day.isBefore(weekStart) && !day.isAfter(_selectedDate);
    } else if (_tabIndex == 2) {
      return day.year == _focusedMonth.year && day.month == _focusedMonth.month;
    } else {
      return day.year == _focusedYear;
    }
  }

  double _computeIncomeForEntriesAndBookings(
    List<ExpenseModel> entries,
    List<BookingModel> bookings,
  ) {
    double income = 0;
    for (final e in entries) {
      if (e.isIncome) income += e.amount;
    }
    if (entries.isEmpty && bookings.isNotEmpty) {
      for (final b in bookings) {
        if (b.status != BookingStatus.free) {
          income += b.advance;
        }
      }
    }
    return income;
  }

  @override
  Widget build(BuildContext context) {
    // Sync Reports automatically when user switches date in Accounts/Booking
    ref.listen<DateTime>(selectedDateProvider, (prev, next) {
      if (prev == null || !AppDateUtils.isSameDay(prev, next)) {
        _syncToDate(next);
      }
    });

    final allBookings = ref.watch(allBookingsProvider);
    final allEntries = ref.watch(allAccountsEntriesProvider);
    final isLoading = ref.watch(bookingsLoadingProvider) ||
        ref.watch(accountsLoadingProvider);

    final filteredBookings = allBookings
        .where(
            (b) => b.status != BookingStatus.free && _isInSelectedRange(b.date))
        .toList();
    final filteredEntries =
        allEntries.where((e) => _isInSelectedRange(e.date)).toList();

    final totalIncome =
        _computeIncomeForEntriesAndBookings(filteredEntries, filteredBookings);
    final totalExpense = filteredEntries
        .where((e) => !e.isIncome)
        .fold<double>(0, (sum, e) => sum + e.amount);
    final netProfit = totalIncome - totalExpense;

    final now = DateTime.now();
    final daysInFocusMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final daysInFocusYear =
        DateTime(_focusedYear + 1, 1, 0).difference(DateTime(_focusedYear, 1, 1)).inDays + 1;
    final periodDaysCount = _tabIndex == 0
        ? 1
        : (_tabIndex == 1
            ? 7
            : (_tabIndex == 2 ? daysInFocusMonth : daysInFocusYear));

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

    // Daily income map for Monthly heatmap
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
        if (b.status != BookingStatus.free &&
            b.date.year == _focusedMonth.year &&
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

                    // Tabs [দৈনিক | সাপ্তাহিক | মাসিক | বার্ষিক]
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
                          _tabButton(3, AppStrings.yearly),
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
                            // Period Navigator (< Label > + Picker)
                            _buildPeriodNavigator(),
                            const SizedBox(height: AppSizes.md),

                            // Tab-specific visual section
                            if (_tabIndex == 1) ...[
                              _buildWeeklyBreakdown(allEntries, allBookings),
                              const SizedBox(height: AppSizes.lg),
                            ] else if (_tabIndex == 2) ...[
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
                                  const Spacer(),
                                  const Text(
                                    'দিনে ট্যাপ করুন',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.lg),
                            ] else if (_tabIndex == 3) ...[
                              _buildYearlyBreakdown(allEntries, allBookings),
                              const SizedBox(height: AppSizes.lg),
                            ],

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
                            const SizedBox(height: AppSizes.md),

                            // Booking & Entry count pill row
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusMd),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  Text(
                                    'মোট বুকিং: ${filteredBookings.length}টি',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  Container(
                                      width: 1,
                                      height: 16,
                                      color: AppColors.border),
                                  Text(
                                    'হিসাব এন্ট্রি: ${filteredEntries.length}টি',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ],
                              ),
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

  Widget _buildPeriodNavigator() {
    String label;
    VoidCallback onPrev;
    VoidCallback onNext;
    VoidCallback onTapLabel;

    if (_tabIndex == 0) {
      label =
          '${_selectedDate.day} ${AppDateUtils.formatMonthYearBn(_selectedDate)}';
      onPrev = () => _changeDay(-1);
      onNext = () => _changeDay(1);
      onTapLabel = _pickDate;
    } else if (_tabIndex == 1) {
      final weekStart = _selectedDate.subtract(const Duration(days: 6));
      label =
          '${DateFormat('d MMM').format(weekStart)} – ${DateFormat('d MMM yyyy').format(_selectedDate)}';
      onPrev = () => _changeWeek(-1);
      onNext = () => _changeWeek(1);
      onTapLabel = _pickDate;
    } else if (_tabIndex == 2) {
      label = AppDateUtils.formatMonthYearBn(_focusedMonth);
      onPrev = () => _changeMonth(-1);
      onNext = () => _changeMonth(1);
      onTapLabel = _pickDate;
    } else {
      label = '$_focusedYear সাল';
      onPrev = () => _changeYear(-1);
      onNext = () => _changeYear(1);
      onTapLabel = _pickYear;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onPrev,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: InkWell(
              onTap: onTapLabel,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 15, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_drop_down_rounded,
                        size: 18, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyBreakdown(
    List<ExpenseModel> allEntries,
    List<BookingModel> allBookings,
  ) {
    final days = List.generate(
      7,
      (i) => _selectedDate.subtract(Duration(days: 6 - i)),
    );
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'সাপ্তাহিক দৈনিক বিশ্লেষণ',
            style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.ink),
          ),
          const SizedBox(height: AppSizes.sm),
          ...days.map((d) {
            final dayEntries = allEntries
                .where((e) => AppDateUtils.isSameDay(e.date, d))
                .toList();
            final dayBookings = allBookings
                .where((b) =>
                    b.status != BookingStatus.free &&
                    AppDateUtils.isSameDay(b.date, d))
                .toList();
            final inc =
                _computeIncomeForEntriesAndBookings(dayEntries, dayBookings);
            final exp = dayEntries
                .where((e) => !e.isIncome)
                .fold<double>(0, (s, e) => s + e.amount);

            return InkWell(
              onTap: () {
                _syncToDate(d);
                setState(() => _tabIndex = 0);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 68,
                      child: Text(
                        '${d.day} ${_bnMonthsShort[d.month - 1]}',
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink),
                      ),
                    ),
                    Text(
                      '${dayBookings.length} বুকিং',
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                    const Spacer(),
                    Text(
                      '+${CurrencyFormatter.format(inc)}',
                      style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary),
                    ),
                    if (exp > 0) ...[
                      const SizedBox(width: 8),
                      Text(
                        '-${CurrencyFormatter.format(exp)}',
                        style: const TextStyle(
                            fontSize: 11.5, color: Color(0xFFC62828)),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildYearlyBreakdown(
    List<ExpenseModel> allEntries,
    List<BookingModel> allBookings,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$_focusedYear সালের মাসভিত্তিক সারসংক্ষেপ',
            style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.ink),
          ),
          const SizedBox(height: AppSizes.sm),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.45,
            ),
            itemCount: 12,
            itemBuilder: (context, idx) {
              final month = idx + 1;
              final mEntries = allEntries
                  .where((e) =>
                      e.date.year == _focusedYear && e.date.month == month)
                  .toList();
              final mBookings = allBookings
                  .where((b) =>
                      b.status != BookingStatus.free &&
                      b.date.year == _focusedYear &&
                      b.date.month == month)
                  .toList();
              final inc =
                  _computeIncomeForEntriesAndBookings(mEntries, mBookings);
              final exp = mEntries
                  .where((e) => !e.isIncome)
                  .fold<double>(0, (s, e) => s + e.amount);
              final net = inc - exp;

              return InkWell(
                onTap: () {
                  setState(() {
                    _focusedMonth = DateTime(_focusedYear, month, 1);
                    _selectedDate = DateTime(_focusedYear, month, 1);
                    _tabIndex = 2;
                  });
                },
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: inc > 0
                        ? AppColors.paidBg.withOpacity(0.55)
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _bnMonthsShort[idx],
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          CurrencyFormatter.format(net),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: net >= 0
                                ? AppColors.primary
                                : const Color(0xFFC62828),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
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
              fontSize: 12.5,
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

            return GestureDetector(
              onTap: () {
                final tapped =
                    DateTime(_focusedMonth.year, _focusedMonth.month, dayNum);
                _syncToDate(tapped);
                ref.read(selectedDateProvider.notifier).state = tapped;
                setState(() => _tabIndex = 0);
              },
              child: Container(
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
