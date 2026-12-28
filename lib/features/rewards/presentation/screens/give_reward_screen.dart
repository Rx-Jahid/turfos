import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/booking_status.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/helpers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../booking/data/models/booking_model.dart';
import '../../../booking/presentation/providers/booking_provider.dart';
import '../../../customers/presentation/providers/customer_provider.dart';
import '../../data/models/reward_models.dart';
import '../providers/rewards_provider.dart';
import '../widgets/close_cycle_dialog.dart';

class GiveRewardScreen extends ConsumerStatefulWidget {
  final String customerName;
  final int rank;
  final int bookings;

  const GiveRewardScreen({
    super.key,
    required this.customerName,
    required this.rank,
    required this.bookings,
  });

  @override
  ConsumerState<GiveRewardScreen> createState() => _GiveRewardScreenState();
}

class _GiveRewardScreenState extends ConsumerState<GiveRewardScreen> {
  bool _isFreeSlotMode = true; // true = ফ্রি স্লট, false = গিফট
  int? _selectedSlotIndex;
  bool _showWinnerLabel = true;
  bool _isSaving = false;
  late DateTime _rewardDate;

  final _giftDescController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _rewardDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _giftDescController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickRewardDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _rewardDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2032),
    );
    if (picked != null) {
      setState(() {
        _rewardDate = picked;
        _selectedSlotIndex = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeCycle = ref.read(rewardsStateProvider.notifier).activeCycle;
    final slots = ref.watch(slotsListProvider);
    final allBookings = ref.watch(allBookingsProvider);
    final bookedIndices = allBookings
        .where((b) =>
            b.status != BookingStatus.free &&
            AppDateUtils.isSameDay(b.date, _rewardDate))
        .map((b) => b.slotIndex)
        .toSet();
    final freeSlots =
        slots.where((s) => !bookedIndices.contains(s.index)).toList();

    if (_selectedSlotIndex == null && freeSlots.isNotEmpty) {
      _selectedSlotIndex = freeSlots.first.index;
    }

    final initial = widget.customerName.trim().isNotEmpty
        ? widget.customerName.trim().substring(0, 1)
        : '?';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.giveReward),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Winner Card
            Container(
              padding: const EdgeInsets.all(AppSizes.lg),
              decoration: BoxDecoration(
                color: AppColors.winnerBg,
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(color: AppColors.winnerBorder),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFFE8F5E9),
                    child: Text(
                      initial,
                      style: const TextStyle(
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
                          widget.customerName,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink),
                        ),
                        Text(
                          'সাইকেল #${activeCycle.cycleNumber} · র‍্যাংক #${widget.rank} · ${widget.bookings} বুকিং',
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF856404)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.emoji_events_outlined,
                      color: Color(0xFF856404), size: 28),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.lg),

            // Segmented Switch [ফ্রি স্লট | গিফট]
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isFreeSlotMode = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _isFreeSlotMode
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusMd),
                        ),
                        child: Text(
                          AppStrings.freeSlot,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color:
                                _isFreeSlotMode ? Colors.white : AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isFreeSlotMode = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !_isFreeSlotMode
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusMd),
                        ),
                        child: Text(
                          'গিফট',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color:
                                !_isFreeSlotMode ? Colors.white : AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.xl),

            if (_isFreeSlotMode) ...[
              const Text('তারিখ',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              InkWell(
                onTap: _pickRewardDate,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                child: Container(
                  padding: const EdgeInsets.all(AppSizes.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${AppDateUtils.formatFullDateBn(_rewardDate)} (${AppDateUtils.formatDayNameBn(_rewardDate)})',
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      const Icon(Icons.calendar_month_outlined,
                          color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.lg),

              const Text('ফাঁকা স্লট বাছাই করুন',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              if (freeSlots.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppSizes.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Text(
                    'এই তারিখে কোনো ফাঁকা স্লট নেই। অন্য তারিখ বাছাই করুন।',
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textSecondary),
                  ),
                )
              else
                ...freeSlots.map((slot) => _slotRadioItem(
                      slot.index,
                      slot.timeRange,
                      slot.defaultPrice,
                    )),
              const SizedBox(height: AppSizes.lg),

              // Winner / Gift Toggle Card
              Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'টাকার বদলে গিফট / উইনার দেখান',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        Switch(
                          value: _showWinnerLabel,
                          activeColor: AppColors.primary,
                          onChanged: (val) =>
                              setState(() => _showWinnerLabel = val),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'স্লটটি ${widget.customerName}-এর নামে বুক হবে, আয়ে যোগ হবে না (৳0)।',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.xl),

              ElevatedButton(
                onPressed: (_isSaving || freeSlots.isEmpty)
                    ? null
                    : () async {
                        final online =
                            await ConnectivityService.ensureOnline(context);
                        if (!online || !context.mounted) return;
                        setState(() => _isSaving = true);

                        final slot = freeSlots.firstWhere(
                          (s) => s.index == _selectedSlotIndex,
                          orElse: () => freeSlots.first,
                        );
                        final customers = ref.read(customersListProvider);
                        final matchedCustomer = customers
                            .where((c) => c.name == widget.customerName)
                            .firstOrNull;
                        final currentUser = ref.read(currentUserProvider);
                        final bookingId = Helpers.generateId();

                        final freeBooking = BookingModel(
                          id: bookingId,
                          slotIndex: slot.index,
                          date: _rewardDate,
                          startTime: slot.startTime,
                          endTime: slot.endTime,
                          slotPrice: slot.defaultPrice,
                          status: _showWinnerLabel
                              ? BookingStatus.winner
                              : BookingStatus.paid,
                          customerName: widget.customerName,
                          customerPhone: matchedCustomer?.phone ?? '',
                          payable: 0,
                          advance: 0,
                          due: 0,
                          note:
                              'রিওয়ার্ড ফ্রি স্লট (সাইকেল #${activeCycle.cycleNumber})',
                          bookedByName: currentUser.name.trim().isNotEmpty
                              ? currentUser.name.trim()
                              : currentUser.userId,
                          bookedByUserId: currentUser.userId,
                        );

                        ref
                            .read(bookingsProvider.notifier)
                            .saveBooking(freeBooking);

                        await ref
                            .read(rewardsStateProvider.notifier)
                            .saveRewardRecord(
                              RewardRecordModel(
                                id: 'reward_${Helpers.generateId()}',
                                cycleNumber: activeCycle.cycleNumber,
                                customerName: widget.customerName,
                                customerPhone: matchedCustomer?.phone ?? '',
                                rank: widget.rank,
                                bookingsCount: widget.bookings,
                                type: 'free_slot',
                                description: 'ফ্রি স্লট (${slot.timeRange})',
                                date: _rewardDate,
                                bookingId: bookingId,
                                createdAt: DateTime.now(),
                              ),
                            );

                        if (!context.mounted) return;
                        await _handlePostRewardFlow(activeCycle);
                      },
                child: Text(_isSaving
                    ? 'সেভ হচ্ছে...'
                    : 'রিওয়ার্ড দিন ও স্লট বুক করুন'),
              ),
            ] else ...[
              // Gift Form
              const Text('গিফটের বিবরণ',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _giftDescController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'যেমন: জার্সি সেট, ট্রফি, ফুটবল বা অন্য কোনো গিফট লিখুন',
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: AppSizes.md),

              const Text('দ্রুত বাছাই',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Row(
                children: [
                  _giftChip('জার্সি'),
                  const SizedBox(width: 8),
                  _giftChip('ফুটবল'),
                  const SizedBox(width: 8),
                  _giftChip('ভাউচার'),
                  const SizedBox(width: 8),
                  _giftChip('ট্রফি'),
                ],
              ),
              const SizedBox(height: AppSizes.lg),

              const Text('দেওয়ার তারিখ',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              InkWell(
                onTap: _pickRewardDate,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                child: Container(
                  padding: const EdgeInsets.all(AppSizes.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppDateUtils.formatFullDateBn(_rewardDate),
                        style: const TextStyle(fontSize: 14),
                      ),
                      const Icon(Icons.calendar_month_outlined,
                          color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.md),

              const Text('নোট (ঐচ্ছিক)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  hintText: 'যেমন: হাতে হাতে দেওয়া হয়েছে',
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: AppSizes.xl),

              ElevatedButton(
                onPressed: _isSaving
                    ? null
                    : () async {
                        final desc = _giftDescController.text.trim();
                        if (desc.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('গিফটের বিবরণ লিখুন')),
                          );
                          return;
                        }
                        final online =
                            await ConnectivityService.ensureOnline(context);
                        if (!online || !context.mounted) return;
                        setState(() => _isSaving = true);

                        final customers = ref.read(customersListProvider);
                        final matchedCustomer = customers
                            .where((c) => c.name == widget.customerName)
                            .firstOrNull;

                        await ref
                            .read(rewardsStateProvider.notifier)
                            .saveRewardRecord(
                              RewardRecordModel(
                                id: 'reward_${Helpers.generateId()}',
                                cycleNumber: activeCycle.cycleNumber,
                                customerName: widget.customerName,
                                customerPhone: matchedCustomer?.phone ?? '',
                                rank: widget.rank,
                                bookingsCount: widget.bookings,
                                type: 'gift',
                                description: desc,
                                date: _rewardDate,
                                note: _noteController.text.trim(),
                                createdAt: DateTime.now(),
                              ),
                            );

                        if (!context.mounted) return;
                        await _handlePostRewardFlow(activeCycle);
                      },
                child: Text(_isSaving ? 'সেভ হচ্ছে...' : 'গিফট দেওয়া হয়েছে'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _handlePostRewardFlow(RewardCycleModel activeCycle) async {
    final cycleRewardsCount = ref
        .read(rewardsStateProvider)
        .records
        .where((r) => r.cycleNumber == activeCycle.cycleNumber)
        .length;

    final shouldClose = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle_rounded,
            color: AppColors.primary, size: 42),
        title: const Text('রিওয়ার্ড সম্পন্ন হয়েছে!'),
        content: Text(
          '${widget.customerName}-কে রিওয়ার্ড দেওয়া হয়েছে (সাইকেল #${activeCycle.cycleNumber}-এ মোট $cycleRewardsCountটি রিওয়ার্ড)।\n\nআপনি কি আরও কাউকে রিওয়ার্ড দিতে চান, নাকি এই সাইকেলটি বন্ধ করতে চান?',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13.5),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('আরও রিওয়ার্ড দিন'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('সাইকেল বন্ধ করুন'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (shouldClose == true) {
      await CloseCycleDialog.show(context);
    }
    if (mounted) {
      context.pop();
    }
  }

  Widget _slotRadioItem(int slotIndex, String time, double price) {
    final isSelected = _selectedSlotIndex == slotIndex;
    return GestureDetector(
      onTap: () => setState(() => _selectedSlotIndex = slotIndex),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: isSelected ? AppColors.primary : AppColors.textTertiary,
              size: 20,
            ),
            const SizedBox(width: AppSizes.md),
            Text(time,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const Spacer(),
            Text(
              '৳${price.toInt()}',
              style: const TextStyle(
                fontSize: 14,
                decoration: TextDecoration.lineThrough,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _giftChip(String label) {
    return Expanded(
      child: OutlinedButton(
        onPressed: () {
          setState(() {
            _giftDescController.text = label;
          });
        },
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 8),
          minimumSize: const Size(0, 36),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}
