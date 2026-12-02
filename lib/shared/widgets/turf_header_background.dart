import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Clean, minimal, unified Emerald-Teal header background used across all 5 tabs.
/// Features a refined 2-stop gradient and subtle hairline architectural arcs.
class TurfHeaderBackground extends StatelessWidget {
  final Widget child;
  final BorderRadiusGeometry borderRadius;

  const TurfHeaderBackground({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.vertical(
      bottom: Radius.circular(20),
    ),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.headerGradient,
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _MinimalHeaderArcPainter(),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _MinimalHeaderArcPainter extends CustomPainter {
  const _MinimalHeaderArcPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final arcPaint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawCircle(Offset(w * 0.92, h * 0.12), w * 0.32, arcPaint);
    canvas.drawCircle(
      Offset(w * 0.92, h * 0.12),
      w * 0.20,
      arcPaint..color = Colors.white.withOpacity(0.04),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Clean, responsive brand + page title block for all tab headers.
/// Ensures "Sabdi Bhai Bhai Turf Zone" never clips or overflows on narrow screens.
class TurfHeaderBrandTitle extends StatelessWidget {
  final String pageTitle;

  const TurfHeaderBrandTitle({
    super.key,
    required this.pageTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.primaryDark,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.5),
                  width: 1,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/splash_logo.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.sports_soccer_rounded,
                    size: 13,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: TurfBrandWordmark(fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            pageTitle,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.15,
            ),
          ),
        ),
      ],
    );
  }
}

/// Athletic, bold-italic uppercase wordmark matching the turf logo typography.
class TurfBrandWordmark extends StatelessWidget {
  final double fontSize;
  final bool stacked;

  const TurfBrandWordmark({
    super.key,
    this.fontSize = 13,
    this.stacked = false,
  });

  static const _limeAccent = Color(0xFFFDA4AF);
  static const _textShadows = [
    Shadow(
      color: Color(0x55000000),
      offset: Offset(0, 1.5),
      blurRadius: 3,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final baseStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
      letterSpacing: 0.7,
      height: 1.05,
      color: Colors.white,
      shadows: _textShadows,
    );

    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          RichText(
            text: TextSpan(
              style: baseStyle,
              children: const [
                TextSpan(text: 'SABDI, '),
                TextSpan(
                  text: 'BHAI BHAI',
                  style: TextStyle(color: _limeAccent),
                ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '— TURF ZONE —',
            style: TextStyle(
              fontSize: fontSize * 0.54,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.italic,
              letterSpacing: 3.0,
              color: Colors.white.withOpacity(0.95),
              shadows: _textShadows,
            ),
          ),
        ],
      );
    }

    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: [
          const TextSpan(text: 'SABDI, '),
          const TextSpan(
            text: 'BHAI BHAI ',
            style: TextStyle(color: _limeAccent),
          ),
          TextSpan(
            text: 'TURF ZONE',
            style: TextStyle(
              fontSize: fontSize * 0.88,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: Colors.white.withOpacity(0.95),
            ),
          ),
        ],
      ),
    );
  }
}
