import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/booking_status.dart';
import '../../../../core/enums/slot_period.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/services/phone_service.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../shared/widgets/liquid_glass_container.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/notification_bell_button.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../../shared/widgets/turf_header_background.dart';
import '../../data/models/booking_model.dart';
import '../providers/booking_provider.dart';
import '../widgets/day_strip.dart';
import '../widgets/slot_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';
import '../../../notifications/presentation/widgets/pending_tasks_dialog.dart';

class BookingListScreen extends ConsumerStatefulWidget {
  const BookingListScreen({super.key});

  @override
  ConsumerState<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends ConsumerState<BookingListScreen> {
  BookingStatus? _selectedStatusFilter;

  // Collapsible state for each period (default: all expanded)
  final Map<SlotPeriod, bool> _periodExpanded = {
    SlotPeriod.morning: true,
    SlotPeriod.midday: true,
    SlotPeriod.night: true,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final hasPending = ref
          .read(notificationsProvider)
          .any((n) => !n.isSeen && !n.isActionTaken);
      if (hasPending) {
        PendingTasksDialog.show(context);
      }
    });
  }

  void _showBookedSlotBottomSheet(BookingModel booking) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
                Text(
                  '${booking.startTime} – ${booking.endTime}',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        booking.customerName,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    StatusBadge(status: booking.status, compact: true),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${booking.customerPhone} · অগ্রিম ${CurrencyFormatter.format(booking.advance)} · বাকি ${CurrencyFormatter.format(booking.due)}',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                ),
                if (booking.bookedByName.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'বুক করেছেন: ${booking.bookedByName}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSizes.xl),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          PhoneService.callNumber(
                            context,
                            booking.customerPhone,
                            customerName: booking.customerName,
                          );
                        },
                        icon: const Icon(Icons.phone_outlined),
                        label: const Text(AppStrings.callClient),
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        PhoneService.sendSms(
                          context,
                          booking.customerPhone,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(52, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Icon(Icons.message_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.md),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.pushNamed(
                      RouteNames.bookingForm,
                      extra: {
                        'slotIndex': booking.slotIndex,
                        'bookingId': booking.id
                      },
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text(AppStrings.edit),
                ),
                const SizedBox(height: AppSizes.sm),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(AppStrings.cancel,
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedDateProvider);
    final bookings = ref.watch(bookingsProvider);
    final isLoading = ref.watch(bookingsLoadingProvider);
    final slots = ref.watch(slotsListProvider);

    final totalSlots = slots.length;
    final totalBooked = bookings.length;
    final freeCount = totalSlots - totalBooked;
    final advanceCount =
        bookings.where((b) => b.status == BookingStatus.advance).length;
    final paidCount =
        bookings.where((b) => b.status == BookingStatus.paid).length;
    final holdCount =
        bookings.where((b) => b.status == BookingStatus.hold).length;
    final winnerCount =
        bookings.where((b) => b.status == BookingStatus.winner).length;

    final filterTabs = [
      (
        status: null,
        label: 'সব',
        count: totalSlots,
        icon: Icons.apps_rounded,
        color: AppColors.ink, // Crisp Slate 900 (#0F172A)
        bgColor: const Color(0xFFE2E8F0), // Clean Slate 200 neutral
      ),
      (
        status: BookingStatus.free,
        label: 'ফাঁকা',
        count: freeCount,
        icon: Icons.event_available_rounded,
        color: AppColors.freeFg,
        bgColor: AppColors.freeBg,
      ),
      (
        status: BookingStatus.advance,
        label: 'অগ্রিম',
        count: advanceCount,
        icon: BookingStatus.advance.icon,
        color: AppColors.advanceFg,
        bgColor: AppColors.advanceBg,
      ),
      (
        status: BookingStatus.paid,
        label: 'পরিশোধ',
        count: paidCount,
        icon: BookingStatus.paid.icon,
        color: AppColors.paidFg,
        bgColor: AppColors.paidBg,
      ),
      (
        status: BookingStatus.hold,
        label: 'হোল্ড',
        count: holdCount,
        icon: BookingStatus.hold.icon,
        color: AppColors.holdFg,
        bgColor: AppColors.holdBg,
      ),
      (
        status: BookingStatus.winner,
        label: 'বিজয়ী',
        count: winnerCount,
        icon: BookingStatus.winner.icon,
        color: AppColors.winnerFg,
        bgColor: AppColors.winnerBg,
      ),
    ];

    final bookingMap = {for (final b in bookings) b.slotIndex: b};

    final filteredSlots = slots.where((s) {
      if (_selectedStatusFilter == null) return true;
      final booking = bookingMap[s.index];
      final status = booking?.status ?? BookingStatus.free;
      return status == _selectedStatusFilter;
    }).toList();

    // Group items into a flat list representing headers and slot items for lazy virtualized rendering
    final listItems = <_BookingListItem>[];
    for (final period in SlotPeriod.values) {
      final periodSlots =
          filteredSlots.where((s) => s.period == period).toList();
      if (periodSlots.isEmpty) continue;

      int bookedCount = 0;
      for (final s in periodSlots) {
        if (bookingMap.containsKey(s.index)) bookedCount++;
      }
      final freeCount = periodSlots.length - bookedCount;
      final isExpanded = _periodExpanded[period] ?? true;

      listItems.add(_BookingListItem.header(
        period: period,
        totalCount: periodSlots.length,
        freeCount: freeCount,
        isExpanded: isExpanded,
      ));

      if (isExpanded) {
        for (final slot in periodSlots) {
          listItems.add(_BookingListItem.slot(slot: slot));
        }
      }
    }

    final hasAnyMatchingSlots = listItems.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LiquidGlassBackground(
        child: Column(
          children: [
          // Top Lush Turf Stadium Header
          TurfHeaderBackground(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSizes.lg, AppSizes.md, AppSizes.lg, AppSizes.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: TurfHeaderBrandTitle(
                                pageTitle: AppStrings.todaysBookings,
                              ),
                            ),
                            // Notification bell with badge '6'
                            const NotificationBellButton(),
                            const SizedBox(width: AppSizes.sm),
                            // '+' button
                            GestureDetector(
                              onTap: () {
                                if (!ref
                                    .read(currentUserProvider)
                                    .hasBookingPermission) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'বুকিং যোগ বা পরিবর্তন করার অনুমতি নেই'),
                                    ),
                                  );
                                  return;
                                }
                                context.pushNamed(RouteNames.bookingForm);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add,
                                    color: Colors.white, size: 24),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),

                        // Month + 'আজ' (যদি অন্য দিন সিলেক্ট থাকে) + 'তারিখ বাছাই' button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppDateUtils.formatMonthYearBn(selectedDate),
                                  style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white),
                                ),
                                if (!AppDateUtils.isToday(selectedDate)) ...[
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () {
                                      final now = DateTime.now();
                                      ref
                                          .read(selectedDateProvider.notifier)
                                          .state = now;
                                      ref
                                          .read(bookingsProvider.notifier)
                                          .updateDate(now);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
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
                            GestureDetector(
                              onTap: () =>
                                  context.pushNamed(RouteNames.datePicker),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  borderRadius:
                                      BorderRadius.circular(AppSizes.radiusSm),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.calendar_month_outlined,
                                        color: Colors.white, size: 15),
                                    SizedBox(width: 4),
                                    Text(
                                      AppStrings.selectDate,
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.sm),

                        // Day strip
                        DayStrip(
                          selectedDate: selectedDate,
                          onDateSelected: (date) {
                            ref.read(selectedDateProvider.notifier).state =
                                date;
                            ref
                                .read(bookingsProvider.notifier)
                                .updateDate(date);
                          },
                        ),
                      ],
                    ),
                  ),
          ),

          // 2-Row Compact Grid Filter Tabs (সব ৬টি স্ট্যাটাস স্ক্রিনেই সম্পূর্ণ ফিট)
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.md, vertical: 8),
            child: Column(
              children: [
                Row(
                  children: [
                    _buildFilterChip(
                      isSelected: _selectedStatusFilter == filterTabs[0].status,
                      onTap: () => setState(
                          () => _selectedStatusFilter = filterTabs[0].status),
                      icon: filterTabs[0].icon,
                      label: filterTabs[0].label,
                      count: filterTabs[0].count,
                      color: filterTabs[0].color,
                      bgColor: filterTabs[0].bgColor,
                    ),
                    const SizedBox(width: 6),
                    _buildFilterChip(
                      isSelected: _selectedStatusFilter == filterTabs[1].status,
                      onTap: () => setState(
                          () => _selectedStatusFilter = filterTabs[1].status),
                      icon: filterTabs[1].icon,
                      label: filterTabs[1].label,
                      count: filterTabs[1].count,
                      color: filterTabs[1].color,
                      bgColor: filterTabs[1].bgColor,
                    ),
                    const SizedBox(width: 6),
                    _buildFilterChip(
                      isSelected: _selectedStatusFilter == filterTabs[2].status,
                      onTap: () => setState(
                          () => _selectedStatusFilter = filterTabs[2].status),
                      icon: filterTabs[2].icon,
                      label: filterTabs[2].label,
                      count: filterTabs[2].count,
                      color: filterTabs[2].color,
                      bgColor: filterTabs[2].bgColor,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _buildFilterChip(
                      isSelected: _selectedStatusFilter == filterTabs[3].status,
                      onTap: () => setState(
                          () => _selectedStatusFilter = filterTabs[3].status),
                      icon: filterTabs[3].icon,
                      label: filterTabs[3].label,
                      count: filterTabs[3].count,
                      color: filterTabs[3].color,
                      bgColor: filterTabs[3].bgColor,
                    ),
                    const SizedBox(width: 6),
                    _buildFilterChip(
                      isSelected: _selectedStatusFilter == filterTabs[4].status,
                      onTap: () => setState(
                          () => _selectedStatusFilter = filterTabs[4].status),
                      icon: filterTabs[4].icon,
                      label: filterTabs[4].label,
                      count: filterTabs[4].count,
                      color: filterTabs[4].color,
                      bgColor: filterTabs[4].bgColor,
                    ),
                    const SizedBox(width: 6),
                    _buildFilterChip(
                      isSelected: _selectedStatusFilter == filterTabs[5].status,
                      onTap: () => setState(
                          () => _selectedStatusFilter = filterTabs[5].status),
                      icon: filterTabs[5].icon,
                      label: filterTabs[5].label,
                      count: filterTabs[5].count,
                      color: filterTabs[5].color,
                      bgColor: filterTabs[5].bgColor,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Slot groups list (Lazy ListView.builder for butter-smooth 60/120fps scrolling)
          Expanded(
            child: isLoading
                ? const LoadingWidget()
                : hasAnyMatchingSlots
                    ? ListView.builder(
                    physics: const ClampingScrollPhysics(),
                    cacheExtent: 500,
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: listItems.length,
                    itemBuilder: (context, index) {
                      final item = listItems[index];
                      if (item.isHeader) {
                        return _buildPeriodHeader(
                          period: item.period!,
                          totalCount: item.totalCount!,
                          freeCount: item.freeCount!,
                          isExpanded: item.isExpanded!,
                        );
                      } else {
                        final slot = item.slot!;
                        final booking = bookingMap[slot.index];
                        return SlotCard(
                          key: ValueKey(slot.index),
                          slot: slot,
                          booking: booking,
                          onTap: () {
                            if (booking != null) {
                              _showBookedSlotBottomSheet(booking);
                            } else {
                              context.pushNamed(
                                RouteNames.bookingForm,
                                extra: {'slotIndex': slot.index},
                              );
                            }
                          },
                        );
                      }
                    },
                  )
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.inbox_outlined,
                              size: 48, color: AppColors.textTertiary),
                          const SizedBox(height: 10),
                          const Text(
                            'এই ফিল্টারে কোনো স্লট নেই',
                            style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedStatusFilter = null;
                              });
                            },
                            child: const Text('সব স্লট দেখুন'),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildPeriodHeader({
    required SlotPeriod period,
    required int totalCount,
    required int freeCount,
    required bool isExpanded,
  }) {
    String timeSubtext;
    Color accentColor;
    Color tintBg;
    IconData icon;

    switch (period) {
      case SlotPeriod.morning:
        timeSubtext = '০৬:০০ – ১২:০০';
        accentColor = AppColors.primary; // Crisp Emerald
        tintBg = AppColors.paidBg;
        icon = Icons.wb_twilight_rounded;
        break;
      case SlotPeriod.midday:
        timeSubtext = '১২:০০ – ১৮:০০';
        accentColor = AppColors.primaryBlue; // Harmonized Teal
        tintBg = AppColors.freeBg;
        icon = Icons.wb_sunny_rounded;
        break;
      case SlotPeriod.night:
        timeSubtext = '১৮:০০ – ২৪:০০';
        accentColor = AppColors.primaryDark; // Deep Emerald
        tintBg = AppColors.paidBg;
        icon = Icons.nights_stay_rounded;
        break;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() {
              _periodExpanded[period] = !isExpanded;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                // Clean architectural vertical pill accent
                Container(
                  width: 4,
                  height: 22,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),

                // Subtle tint icon capsule
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: tintBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 13,
                    color: accentColor,
                  ),
                ),
                const SizedBox(width: 8),

                // Period Name + Time Range (Flexible so it adapts smoothly to any screen width)
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        period.label,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          timeSubtext,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 6),

                // Chic status count pill
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: freeCount > 0 ? tintBg : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$totalCountটি স্লট · $freeCount ফাঁকা',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color:
                            freeCount > 0 ? accentColor : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 2),

                // Minimalist rotation chevron
                AnimatedRotation(
                  turns: isExpanded ? 0 : -0.25,
                  duration: const Duration(milliseconds: 180),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFF94A3B8),
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required bool isSelected,
    required VoidCallback onTap,
    required IconData icon,
    required String label,
    required int count,
    required Color color,
    required Color bgColor,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? bgColor : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? color.withOpacity(0.55) : AppColors.border,
                width: isSelected ? 1.4 : 1.0,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 13,
                      color: isSelected ? color : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected ? color : AppColors.ink,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withOpacity(0.14)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? color : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BookingListItem {
  final bool isHeader;
  final SlotPeriod? period;
  final int? totalCount;
  final int? freeCount;
  final bool? isExpanded;
  final dynamic slot;

  _BookingListItem.header({
    required this.period,
    required this.totalCount,
    required this.freeCount,
    required this.isExpanded,
  })  : isHeader = true,
        slot = null;

  _BookingListItem.slot({
    required this.slot,
  })  : isHeader = false,
        period = null,
        totalCount = null,
        freeCount = null,
        isExpanded = null;
}
