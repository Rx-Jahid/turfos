import 'package:flutter/material.dart';

/// Clean, Minimal Light & Unified Emerald-Teal Design Tokens
class AppColors {
  AppColors._();

  // Brand — Unified Emerald-Teal
  static const Color primary = Color(0xFF059669); // Emerald 600
  static const Color primaryLight = Color(0xFF10B981); // Emerald 500
  static const Color primaryDark = Color(0xFF047857); // Emerald 700
  static const Color primaryBlue = Color(0xFF0D9488); // Teal 600 (harmonized)
  static const Color primaryAccent = Color(0xFF14B8A6); // Teal 500

  // Header Gradient — Subtle, cohesive Emerald to Teal
  static const LinearGradient headerGradient = LinearGradient(
    colors: [
      Color(0xFF047857), // Emerald 700
      Color(0xFF0D9488), // Teal 600
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Canvas & Surfaces — Crisp Minimal Light
  static const Color background = Color(0xFFF8FAFC); // Crisp Slate 50
  static const Color surface = Colors.white; // Pure White Cards
  static const Color ink = Color(0xFF0F172A); // Slate 900
  static const Color border = Color(0xFFE2E8F0); // Slate 200
  static const Color glassBorder = Color(0xFFE2E8F0);

  // Status — Paid (Emerald)
  static const Color paidFg = Color(0xFF047857);
  static const Color paidBg = Color(0xFFECFDF5);
  static const Color paidBorder = Color(0xFFA7F3D0);
  static const Color paidCardBg = Colors.white;

  // Status — Free (Teal)
  static const Color freeFg = Color(0xFF0F766E);
  static const Color freeBg = Color(0xFFF0FDFA);
  static const Color freeBorder = Color(0xFF99F6E4);
  static const Color freeCardBg = Colors.white;

  // Status — Advance (Ocean Blue)
  static const Color advanceFg = Color(0xFF0369A1);
  static const Color advanceBg = Color(0xFFF0F9FF);
  static const Color advanceBorder = Color(0xFFBAE6FD);
  static const Color advanceCardBg = Colors.white;

  // Status — Hold (Warm Amber)
  static const Color holdFg = Color(0xFFB45309);
  static const Color holdBg = Color(0xFFFFFBEB);
  static const Color holdBorder = Color(0xFFFDE68A);
  static const Color holdCardBg = Colors.white;

  // Status — Winner (Subtle Indigo)
  static const Color winnerFg = Color(0xFF4338CA);
  static const Color winnerBg = Color(0xFFEEF2FF);
  static const Color winnerBorder = Color(0xFFC7D2FE);
  static const Color winnerCardBg = Colors.white;

  // Danger / Due
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerBg = Color(0xFFFEF2F2);
  static const Color dangerBorder = Color(0xFFFECACA);

  // Text
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textTertiary = Color(0xFF64748B);
  static const Color textOnPrimary = Colors.white;

  // Misc
  static const Color divider = Color(0xFFF1F5F9);
}
