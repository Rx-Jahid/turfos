import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Clean minimal light background wrapper used across all tab screens.
class LiquidGlassBackground extends StatelessWidget {
  final Widget child;

  const LiquidGlassBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: child,
    );
  }
}
