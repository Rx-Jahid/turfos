import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/booking_status.dart';
import '../../../../core/utils/date_utils.dart';
import '../providers/booking_provider.dart';

class DatePickerScreen extends ConsumerStatefulWidget {
  const DatePickerScreen({super.key});

  @override
  ConsumerState<DatePickerScreen> createState() => _DatePickerScreenState();
}

class _DatePickerScreenState extends ConsumerState<DatePickerScreen> {
  late DateTime _selected;
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    _selected = ref.read(selectedDateProvider);
    _displayedMonth = DateTime(_selected.year, _selected.month, 1);
  }

  void _jump(int days) {
    setState(() {
      _selected = DateTime.now().add(Duration(days: days));
      _displayedMonth = DateTime(_selected.year, _selected.month, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final allBookings = ref.watch(allBookingsProvider);
    final slots = ref.watch(slotsListProvider);
    final activeBookings =
        allBookings.where((b) => b.status != BookingStatus.free).toList();
    final bookedDates = activeBookings
        .map((b) => DateTime(b.date.year, b.date.month, b.date.day))
        .toSet();
    final selectedBookedSlots = activeBookings
        .where((b) => AppDateUtils.isSameDay(b.date, _selected))
        .map((b) => b.slotIndex)
        .toSet()
        .length;
    final totalSlots = slots.length;
    final freeSlots = (totalSlots - selectedBookedSlots).clamp(0, totalSlots);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.selectDate),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Column(
            children: [
              // Quick Jump Chips (Page 12)
              Row(
                children: [
                  _quickChip('আজ', 0),
                  const SizedBox(width: 6),
                  _quickChip('আগামীকাল', 1),
                  const SizedBox(width: 6),
                  _quickChip('১ সপ্তাহ পর', 7),
                  const SizedBox(width: 6),
                  _quickChip('১ মাস পর', 30),
                ],
              ),
              const SizedBox(height: AppSizes.lg),

              // Month & Year Selector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month - 1, 1);
                      });
                    },
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          AppDateUtils.formatMonthYearBn(_displayedMonth),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 1);
                      });
                    },
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),

              // Calendar Grid with Days
              Expanded(
                child: _buildCalendarGrid(bookedDates),
              ),

              // Legend
              const Row(
                children: [
                  Icon(Icons.circle, color: AppColors.primary, size: 8),
                  SizedBox(width: 6),
                  Text('বুকিং আছে', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox(height: AppSizes.md),

              // Selected day summary
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSizes.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppDateUtils.formatFullDateBn(_selected)} (${AppDateUtils.formatDayNameBn(_selected)})',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$selectedBookedSlotsটি বুকিং · $freeSlotsটি স্লট ফাঁকা',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.lg),

              // Bottom action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      child: const Text(AppStrings.cancel),
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        ref.read(selectedDateProvider.notifier).state = _selected;
                        ref.read(bookingsProvider.notifier).updateDate(_selected);
                        context.pop();
                      },
                      child: const Text('এই তারিখ দেখুন'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickChip(String label, int days) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _jump(days),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.ink),
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarGrid(Set<DateTime> bookedDates) {
    const weekdays = ['রবি', 'সোম', 'মঙ্গল', 'বুধ', 'বৃহ', 'শুক্র', 'শনি'];
    final daysInMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final firstWeekday = DateTime(_displayedMonth.year, _displayedMonth.month, 1).weekday % 7;

    return Column(
      children: [
        // Weekday header
        Row(
          children: weekdays.map((w) {
            return Expanded(
              child: Center(
                child: Text(
                  w,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),

        // Grid
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemCount: firstWeekday + daysInMonth,
            itemBuilder: (context, index) {
              if (index < firstWeekday) {
                return const SizedBox.shrink();
              }
              final dayNum = index - firstWeekday + 1;
              final dayDate = DateTime(_displayedMonth.year, _displayedMonth.month, dayNum);
              final isSelected = AppDateUtils.isSameDay(dayDate, _selected);
              final hasBooking = bookedDates.contains(dayDate);

              return GestureDetector(
                onTap: () => setState(() => _selected = dayDate),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNum',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : AppColors.ink,
                        ),
                      ),
                      if (hasBooking) ...[
                        const SizedBox(height: 2),
                        Icon(
                          Icons.circle,
                          size: 4,
                          color: isSelected ? Colors.white : AppColors.primary,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
