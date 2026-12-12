import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/booking_status.dart';
import '../../../../core/enums/discount_type.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/booking_model.dart';
import '../providers/booking_provider.dart';

class BookingFormScreen extends ConsumerStatefulWidget {
  final int? slotIndex;
  final String? bookingId;
  final String? initialCustomerName;
  final String? initialCustomerPhone;

  const BookingFormScreen({
    super.key,
    this.slotIndex,
    this.bookingId,
    this.initialCustomerName,
    this.initialCustomerPhone,
  });

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends ConsumerState<BookingFormScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _discountController = TextEditingController();
  final _advanceController = TextEditingController(text: '1000');

  late int _slotIndex;
  late DateTime _selectedDate;
  BookingStatus _status = BookingStatus.advance;
  DiscountType _discountType = DiscountType.percentage;

  @override
  void initState() {
    super.initState();
    _slotIndex = widget.slotIndex ?? 1;
    _selectedDate = ref.read(selectedDateProvider);

    if (widget.initialCustomerName != null &&
        widget.initialCustomerName!.trim().isNotEmpty) {
      _nameController.text = widget.initialCustomerName!.trim();
    }
    if (widget.initialCustomerPhone != null &&
        widget.initialCustomerPhone!.trim().isNotEmpty) {
      _phoneController.text = widget.initialCustomerPhone!.trim();
    }

    if (widget.bookingId != null) {
      final existing = ref
          .read(allBookingsProvider)
          .where((b) => b.id == widget.bookingId)
          .firstOrNull;
      if (existing != null) {
        _nameController.text = existing.customerName;
        _phoneController.text = existing.customerPhone;
        _addressController.text = existing.customerAddress;
        _status = existing.status;
        _slotIndex = existing.slotIndex;
        _selectedDate = existing.date;
        _discountType = existing.discountType;
        _discountController.text = existing.discountValue > 0
            ? existing.discountValue.toInt().toString()
            : '';
        _advanceController.text = existing.advance.toInt().toString();
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _discountController.dispose();
    _advanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final canDiscount = currentUser.hasDiscountPermission;
    final canEditBooking = currentUser.hasBookingPermission;
    final slots = ref.watch(slotsListProvider);
    final currentSlot = slots.firstWhere((s) => s.index == _slotIndex,
        orElse: () => slots.first);
    final selectedDate = _selectedDate;

    final slotPrice = currentSlot.defaultPrice;
    final discountVal =
        canDiscount ? (double.tryParse(_discountController.text) ?? 0) : 0.0;
    final discountAmount = Helpers.calculateDiscount(
      slotPrice,
      discountVal,
      _discountType == DiscountType.percentage,
    );
    final payable =
        (slotPrice - discountAmount).clamp(0.0, double.infinity).toDouble();
    final advance = double.tryParse(_advanceController.text) ?? 0;
    final due = (payable - advance).clamp(0.0, double.infinity).toDouble();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.bookingId == null
            ? AppStrings.bookingForm
            : AppStrings.editBooking),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name
            AppTextField(
              label: AppStrings.customerName,
              hint: 'কাস্টমারের নাম ',
              controller: _nameController,
            ),

            // Phone
            AppTextField(
              label: AppStrings.phone,
              hint: '01XXX-XXXXXX',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
            ),

            // Address
            AppTextField(
              label: AppStrings.address,
              hint: 'ঠিকানা',
              controller: _addressController,
            ),

            // Date & Slot Selector
            const Text(
              AppStrings.dateTime,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: _showDateAndSlotPicker,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.lg, vertical: AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded,
                        size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${AppDateUtils.formatFullDateBn(selectedDate)} (${AppDateUtils.formatDayNameBn(selectedDate)}) · ${currentSlot.timeRange}',
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink),
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textTertiary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.md),

            // Status Selector (Hold, Advance, Paid)
            const Text(
              AppStrings.status,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                _buildStatusChoice(BookingStatus.hold),
                const SizedBox(width: AppSizes.sm),
                _buildStatusChoice(BookingStatus.advance),
                const SizedBox(width: AppSizes.sm),
                _buildStatusChoice(BookingStatus.paid),
              ],
            ),
            const SizedBox(height: AppSizes.lg),

            // Discount Row
            Row(
              children: [
                const Text(
                  AppStrings.discount,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary),
                ),
                if (!canDiscount) ...[
                  const SizedBox(width: 8),
                  const Text(
                    '(ডিসকাউন্টের অনুমতি নেই)',
                    style: TextStyle(fontSize: 11, color: AppColors.danger),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            AbsorbPointer(
              absorbing: !canDiscount,
              child: Opacity(
                opacity: canDiscount ? 1.0 : 0.5,
                child: Row(
                  children: [
                    // Type toggle (৳ টাকা / % শতাংশ)
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          _buildDiscountTypeTab(DiscountType.amount, '৳ টাকা'),
                          _buildDiscountTypeTab(
                              DiscountType.percentage, '% শতাংশ'),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSizes.md),
                    // Value Input
                    Expanded(
                      child: TextField(
                        controller: _discountController,
                        enabled: canDiscount,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          suffixText:
                              _discountType == DiscountType.percentage
                                  ? '%'
                                  : '৳',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.lg),

            // Calculation Breakdown Card (Page 2)
            Container(
              padding: const EdgeInsets.all(AppSizes.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _calcRow(AppStrings.slotPrice,
                      CurrencyFormatter.format(slotPrice)),
                  const SizedBox(height: 8),
                  if (discountAmount > 0) ...[
                    _calcRow(
                      'ডিসকাউন্ট (${discountVal.toInt()}${_discountType == DiscountType.percentage ? '%' : '৳'})',
                      '−${CurrencyFormatter.format(discountAmount)}',
                      valueColor: AppColors.danger,
                    ),
                    const SizedBox(height: 8),
                  ],
                  const Divider(color: AppColors.border, height: 1),
                  const SizedBox(height: 8),
                  _calcRow(
                    AppStrings.totalPayable,
                    CurrencyFormatter.format(payable),
                    isBold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.md),

            // Advance & Due
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: '${AppStrings.advance} (৳)',
                    controller: _advanceController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: AppTextField(
                    label: '${AppStrings.due} (৳)',
                    hint: CurrencyFormatter.formatPlain(due),
                    readOnly: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.xl),

            // Actions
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
                    onPressed: !canEditBooking
                        ? null
                        : () async {
                      final online =
                          await ConnectivityService.ensureOnline(context);
                      if (!online || !context.mounted) return;
                      final newBooking = BookingModel(
                        id: widget.bookingId ?? Helpers.generateId(),
                        slotIndex: _slotIndex,
                        date: selectedDate,
                        startTime: currentSlot.startTime,
                        endTime: currentSlot.endTime,
                        slotPrice: slotPrice,
                        status: _status,
                        customerName: _nameController.text.trim().isEmpty
                            ? 'কাস্টমার'
                            : _nameController.text.trim(),
                        customerPhone: _phoneController.text.trim().isEmpty
                            ? '01700-000000'
                            : _phoneController.text.trim(),
                        customerAddress: _addressController.text.trim(),
                        discountType: _discountType,
                        discountValue: discountVal,
                        discountAmount: discountAmount,
                        payable: payable,
                        advance: advance,
                        due: due,
                        bookedByName: currentUser.name.trim().isNotEmpty
                            ? currentUser.name.trim()
                            : currentUser.userId,
                        bookedByUserId: currentUser.userId,
                      );
                      ref.read(selectedDateProvider.notifier).state =
                          selectedDate;
                      ref
                          .read(bookingsProvider.notifier)
                          .saveBooking(newBooking);
                      context.pop();
                    },
                    child: const Text(AppStrings.save),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDateAndSlotPicker() async {
    DateTime tempDate = _selectedDate;
    int tempSlot = _slotIndex;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final slots = ref.read(slotsListProvider);
            final allBookings = ref.read(allBookingsProvider);
            final dayBookings = allBookings
                .where((b) =>
                    b.status != BookingStatus.free &&
                    AppDateUtils.isSameDay(b.date, tempDate) &&
                    b.id != widget.bookingId)
                .toList();
            final bookedSlotIndices =
                dayBookings.map((b) => b.slotIndex).toSet();

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.78,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSizes.lg, AppSizes.md, AppSizes.lg, AppSizes.lg),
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
                      const SizedBox(height: AppSizes.md),
                      const Text(
                        'তারিখ ও স্লট নির্বাচন করুন',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: AppSizes.md),

                      // Date Picker Row
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: tempDate,
                            firstDate: DateTime(2023),
                            lastDate: DateTime(2032),
                          );
                          if (picked != null) {
                            setSheetState(() => tempDate = picked);
                          }
                        },
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.paidBg.withOpacity(0.5),
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusMd),
                            border: Border.all(
                                color: AppColors.primary.withOpacity(0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_month_rounded,
                                  color: AppColors.primary, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${AppDateUtils.formatFullDateBn(tempDate)} (${AppDateUtils.formatDayNameBn(tempDate)})',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                              const Text(
                                'পরিবর্তন',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.md),
                      const Text(
                        'সময় / স্লট বাছাই করুন',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.sm),

                      // Slot List
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: slots.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 6),
                          itemBuilder: (_, index) {
                            final slot = slots[index];
                            final isBooked =
                                bookedSlotIndices.contains(slot.index);
                            final isSelected = tempSlot == slot.index;

                            return InkWell(
                              onTap: isBooked
                                  ? null
                                  : () {
                                      setSheetState(
                                          () => tempSlot = slot.index);
                                    },
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusMd),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isBooked
                                      ? AppColors.background
                                      : (isSelected
                                          ? AppColors.primary.withOpacity(0.1)
                                          : AppColors.surface),
                                  borderRadius:
                                      BorderRadius.circular(AppSizes.radiusMd),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isSelected
                                          ? Icons.radio_button_checked_rounded
                                          : Icons.radio_button_off_rounded,
                                      size: 18,
                                      color: isBooked
                                          ? AppColors.textTertiary
                                          : (isSelected
                                              ? AppColors.primary
                                              : AppColors.textSecondary),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        slot.timeRange,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: isBooked
                                              ? AppColors.textTertiary
                                              : AppColors.ink,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: isBooked
                                            ? const Color(0xFFFEE2E2)
                                            : AppColors.paidBg,
                                        borderRadius: BorderRadius.circular(
                                            AppSizes.radiusFull),
                                      ),
                                      child: Text(
                                        isBooked
                                            ? 'বুকড'
                                            : CurrencyFormatter.format(
                                                slot.defaultPrice),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isBooked
                                              ? const Color(0xFFC62828)
                                              : AppColors.paidFg,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSizes.md),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedDate = tempDate;
                            _slotIndex = tempSlot;
                          });
                          Navigator.pop(ctx);
                        },
                        child: const Text('নিশ্চিত করুন'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatusChoice(BookingStatus status) {
    final isSelected = _status == status;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _status = status),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? status.backgroundColor : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            border: Border.all(
              color: isSelected ? status.foregroundColor : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(status.icon, size: 16, color: status.foregroundColor),
              const SizedBox(width: 4),
              Text(
                status.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? status.foregroundColor : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDiscountTypeTab(DiscountType type, String label) {
    final isSelected = _discountType == type;
    return GestureDetector(
      onTap: () => setState(() => _discountType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd - 2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.ink,
          ),
        ),
      ),
    );
  }

  Widget _calcRow(String label, String value,
      {bool isBold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 14 : 13,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
            color: isBold ? AppColors.ink : AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 15 : 13,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: valueColor ?? (isBold ? AppColors.primary : AppColors.ink),
          ),
        ),
      ],
    );
  }
}
