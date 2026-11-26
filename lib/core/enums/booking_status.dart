import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

enum BookingStatus {
  paid,
  advance,
  hold,
  free,
  winner;

  String get label {
    switch (this) {
      case BookingStatus.paid:
        return 'পরিশোধ';
      case BookingStatus.advance:
        return 'অগ্রিম';
      case BookingStatus.hold:
        return 'হোল্ড';
      case BookingStatus.free:
        return 'ফাঁকা';
      case BookingStatus.winner:
        return 'বিজয়ী';
    }
  }

  String get labelEn {
    switch (this) {
      case BookingStatus.paid:
        return 'Paid';
      case BookingStatus.advance:
        return 'Advance';
      case BookingStatus.hold:
        return 'Hold';
      case BookingStatus.free:
        return 'Free';
      case BookingStatus.winner:
        return 'Winner';
    }
  }

  Color get foregroundColor {
    switch (this) {
      case BookingStatus.paid:
        return AppColors.paidFg;
      case BookingStatus.advance:
        return AppColors.advanceFg;
      case BookingStatus.hold:
        return AppColors.holdFg;
      case BookingStatus.free:
        return AppColors.freeFg;
      case BookingStatus.winner:
        return AppColors.winnerFg;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case BookingStatus.paid:
        return AppColors.paidBg;
      case BookingStatus.advance:
        return AppColors.advanceBg;
      case BookingStatus.hold:
        return AppColors.holdBg;
      case BookingStatus.free:
        return AppColors.freeBg;
      case BookingStatus.winner:
        return AppColors.winnerBg;
    }
  }

  Color get borderColor {
    switch (this) {
      case BookingStatus.paid:
        return AppColors.paidBorder;
      case BookingStatus.advance:
        return AppColors.advanceBorder;
      case BookingStatus.hold:
        return AppColors.holdBorder;
      case BookingStatus.free:
        return AppColors.freeBorder;
      case BookingStatus.winner:
        return AppColors.winnerBorder;
    }
  }

  Color get cardBackgroundColor {
    switch (this) {
      case BookingStatus.paid:
        return AppColors.paidCardBg;
      case BookingStatus.advance:
        return AppColors.advanceCardBg;
      case BookingStatus.hold:
        return AppColors.holdCardBg;
      case BookingStatus.free:
        return AppColors.freeCardBg;
      case BookingStatus.winner:
        return AppColors.winnerCardBg;
    }
  }

  IconData get icon {
    switch (this) {
      case BookingStatus.paid:
        return Icons.check_circle_rounded;
      case BookingStatus.advance:
        return Icons.pie_chart_rounded;
      case BookingStatus.hold:
        return Icons.schedule_rounded;
      case BookingStatus.free:
        return Icons.add_circle_outline_rounded;
      case BookingStatus.winner:
        return Icons.emoji_events_rounded;
    }
  }
}
