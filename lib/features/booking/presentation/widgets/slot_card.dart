import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/slot_config.dart';
import '../../../../core/enums/booking_status.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/models/booking_model.dart';

/// Clean, human-crafted turf slot card with clear typographic hierarchy
/// and purposeful status indicators.
class SlotCard extends StatelessWidget {
  final SlotDefinition slot;
  final BookingModel? booking;
  final VoidCallback onTap;

  const SlotCard({
    super.key,
    required this.slot,
    this.booking,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isBooked = booking != null;
    final status = booking?.status ?? BookingStatus.free;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isBooked ? status.borderColor : AppColors.border,
          width: 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: isBooked
                ? _buildBookedView(context, booking!, status)
                : _buildFreeView(context),
          ),
        ),
      ),
    );
  }

  // --- FREE (AVAILABLE) SLOT VIEW ---
  Widget _buildFreeView(BuildContext context) {
    return Row(
      children: [
        // Time & Default Price
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  slot.timeRange,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'মূল্য ${CurrencyFormatter.format(slot.defaultPrice)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 12),

        // Clean "+ বুক করুন" Button
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6.5),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded, size: 14, color: Colors.white),
              SizedBox(width: 3),
              Text(
                'বুক করুন',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- BOOKED SLOT VIEW ---
  Widget _buildBookedView(
    BuildContext context,
    BookingModel b,
    BookingStatus status,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Row 1: Time + Slot Total Price + Status Badge
        Row(
          children: [
            // Time range & total price
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        slot.timeRange,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '· ${CurrencyFormatter.format(b.payable)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Clean Status Badge
            StatusBadge(status: status, compact: true),
          ],
        ),

        // Subtle Hairline Divider
        Container(
          height: 1,
          color: const Color(0xFFF1F5F9),
          margin: const EdgeInsets.symmetric(vertical: 8),
        ),

        // Row 2: Customer Info on Left + Clean Financial Breakdown on Right
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left: Customer Name & Phone
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    b.customerName,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          b.customerPhone,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Tap to call icon
                      InkWell(
                        borderRadius: BorderRadius.circular(4),
                        onTap: () {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${b.customerName} কে কল করা হচ্ছে (${b.customerPhone})...'),
                              duration: const Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(1.5),
                          child: Icon(
                            Icons.phone_outlined,
                            size: 13,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      if (b.note != null && b.note!.trim().isNotEmpty) ...[
                        const SizedBox(width: 4),
                        Tooltip(
                          message: b.note!,
                          child: const Icon(
                            Icons.sticky_note_2_outlined,
                            size: 12,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Right: Clean Financial Accounting Text
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: _buildFinancialSummary(b),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Accounting Summary
  Widget _buildFinancialSummary(BookingModel b) {
    if (b.status == BookingStatus.paid) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_rounded, size: 12, color: Color(0xFF059669)),
              SizedBox(width: 3),
              Text(
                'পরিশোধিত',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF059669),
                ),
              ),
            ],
          ),
          SizedBox(height: 1),
          Text(
            'বাকি নেই',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFF94A3B8),
            ),
          ),
        ],
      );
    } else if (b.status == BookingStatus.advance) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'জমা: ${CurrencyFormatter.format(b.advance)}',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            'বাকি: ${CurrencyFormatter.format(b.due)}',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFFDC2626),
            ),
          ),
        ],
      );
    } else if (b.status == BookingStatus.hold) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'অগ্রিম দেওয়া হয়নি',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.holdFg,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            'বাকি ${CurrencyFormatter.format(b.slotPrice)}',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      );
    } else if (b.status == BookingStatus.winner) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.emoji_events_rounded, size: 13, color: AppColors.winnerFg),
              SizedBox(width: 3),
              Text(
                AppStrings.gift,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.winnerFg,
                ),
              ),
            ],
          ),
          SizedBox(height: 1),
          Text(
            'ফ্রি স্লট',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }
}
