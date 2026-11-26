import 'package:flutter/material.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/enums/booking_status.dart';

class StatusBadge extends StatelessWidget {
  final BookingStatus status;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        border: Border.all(
          color: status.borderColor,
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            status.icon,
            size: compact ? 11 : 13,
            color: status.foregroundColor,
          ),
          const SizedBox(width: 3.5),
          Text(
            status.label,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              color: status.foregroundColor,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
