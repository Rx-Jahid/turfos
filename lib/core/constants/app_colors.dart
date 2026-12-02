import 'package:flutter/material.dart';

/// Midnight Plum, Berry Magenta & Coral-Rose Palette
/// Inspired by the uploaded concentric radial artwork:
/// Deep Plum (#240B36), Royal Berry (#6C1D5F / #D9467A), Coral-Peach (#F2707D / #F79489).
class AppColors {
  AppColors._();

  // Brand — Midnight Plum, Berry & Coral
  static const Color primary = Color(0xFF6C1D5F); // Royal Plum-Magenta
  static const Color primaryLight = Color(0xFFD9467A); // Vibrant Berry Rose
  static const Color primaryDark = Color(0xFF240B36); // Deep Midnight Plum
  static const Color primaryBlue = Color(0xFF8E246E); // Berry Plum
  static const Color primaryAccent = Color(0xFFF2707D); // Warm Coral Glow
  static const Color goldAccent = Color(0xFFF79489); // Soft Peach-Coral
  static const Color cream = Color(0xFFFDE8E8); // Soft Blush

  // Header Gradient — Deep Midnight Plum to Vibrant Berry-Rose
  static const LinearGradient headerGradient = LinearGradient(
    colors: [
      Color(0xFF240B36), // Deep Midnight Plum
      Color(0xFF7B1F65), // Royal Berry-Magenta
      Color(0xFFD63B74), // Vibrant Berry-Rose
    ],
    stops: [0.0, 0.55, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Action / Highlight Gradient
  static const LinearGradient greenGradient = LinearGradient(
    colors: [
      Color(0xFF4A1259), // Deep Plum
      Color(0xFFC2316B), // Berry Magenta
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Soft Blush-Coral Surface Gradient
  static const LinearGradient softGreenGradient = LinearGradient(
    colors: [
      Color(0xFFFDF0F3),
      Color(0xFFFCE2E8),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Canvas & Surfaces — Soft Blush-White & Crisp White Cards
  static const Color background = Color(0xFFFCF6F8);
  static const Color surface = Colors.white;
  static const Color ink = Color(0xFF240B36);
  static const Color border = Color(0xFFEDD8E2);
  static const Color glassBorder = Color(0xFFEDD8E2);

  // Status — Paid (Royal Plum)
  static const Color paidFg = Color(0xFF6C1D5F);
  static const Color paidBg = Color(0xFFFAEDF4);
  static const Color paidBorder = Color(0xFFE5C1D6);
  static const Color paidCardBg = Colors.white;

  // Status — Free (Soft Blush-Rose matching the theme)
  static const Color freeFg = Color(0xFF9D2A5C);
  static const Color freeBg = Color(0xFFFEF5F8);
  static const Color freeBorder = Color(0xFFF3C6D6);
  static const Color freeCardBg = Colors.white;

  // Status — Advance (Warm Coral-Peach)
  static const Color advanceFg = Color(0xFFC2410C);
  static const Color advanceBg = Color(0xFFFFF1ED);
  static const Color advanceBorder = Color(0xFFFBC5B5);
  static const Color advanceCardBg = Colors.white;

  // Status — Hold (Muted Plum-Slate)
  static const Color holdFg = Color(0xFF5B4B63);
  static const Color holdBg = Color(0xFFF5F1F7);
  static const Color holdBorder = Color(0xFFDCD2E2);
  static const Color holdCardBg = Colors.white;

  // Status — Winner (Berry Rose)
  static const Color winnerFg = Color(0xFF9D174D);
  static const Color winnerBg = Color(0xFFFCE7F3);
  static const Color winnerBorder = Color(0xFFF472B6);
  static const Color winnerCardBg = Colors.white;

  // Danger / Due
  static const Color danger = Color(0xFFD62828);
  static const Color dangerBg = Color(0xFFFDECEC);
  static const Color dangerBorder = Color(0xFFF5B7B7);

  // Text
  static const Color textPrimary = Color(0xFF240B36);
  static const Color textSecondary = Color(0xFF5B4B63);
  static const Color textTertiary = Color(0xFF7D6C85);
  static const Color textOnPrimary = Colors.white;

  // Misc
  static const Color divider = Color(0xFFF6E8EE);
}
