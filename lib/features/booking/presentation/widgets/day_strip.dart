import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/utils/date_utils.dart';

class DayStrip extends StatefulWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const DayStrip({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  State<DayStrip> createState() => _DayStripState();
}

class _DayStripState extends State<DayStrip> {
  static const int _rangeRadius = 30; // 61 days total (-30 .. +30)
  static const double _itemWidth = 54.0;
  static const double _itemMargin = 3.0;
  static const double _itemExtent = _itemWidth + (_itemMargin * 2);

  late final ScrollController _scrollController;
  late DateTime _anchorDate;
  bool _playedPeek = false;
  Timer? _peekTimer;

  @override
  void initState() {
    super.initState();
    _anchorDate = _normalize(widget.selectedDate);
    _scrollController = ScrollController(
      initialScrollOffset: (_rangeRadius - 2) * _itemExtent,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _jumpToDate(widget.selectedDate);
      _scheduleScrollPeekHint();
    });
  }

  @override
  void didUpdateWidget(covariant DayStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!AppDateUtils.isSameDay(oldWidget.selectedDate, widget.selectedDate)) {
      final diff = _normalize(widget.selectedDate).difference(_anchorDate).inDays;
      if (diff.abs() > _rangeRadius - 3) {
        _anchorDate = _normalize(widget.selectedDate);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _jumpToDate(widget.selectedDate);
        });
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _animateToDate(widget.selectedDate);
        });
      }
    }
  }

  @override
  void dispose() {
    _peekTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  double _offsetForDate(DateTime date) {
    if (!_scrollController.hasClients) return 0;
    final diff = _normalize(date).difference(_anchorDate).inDays;
    final index = (_rangeRadius + diff).clamp(0, _rangeRadius * 2);
    final viewportWidth = _scrollController.position.viewportDimension;
    final target = (index * _itemExtent) - (viewportWidth / 2) + (_itemExtent / 2);
    return target.clamp(
      _scrollController.position.minScrollExtent,
      _scrollController.position.maxScrollExtent,
    );
  }

  void _jumpToDate(DateTime date) {
    if (!_scrollController.hasClients) return;
    _scrollController.jumpTo(_offsetForDate(date));
  }

  void _animateToDate(DateTime date) {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _offsetForDate(date),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  /// Subtle peek animation on first render so users immediately notice
  /// that the date strip is horizontally scrollable.
  void _scheduleScrollPeekHint() {
    if (_playedPeek || !mounted || !_scrollController.hasClients) return;
    _playedPeek = true;
    _peekTimer = Timer(const Duration(milliseconds: 350), () async {
      if (!mounted || !_scrollController.hasClients) return;
      final base = _offsetForDate(widget.selectedDate);
      final maxExt = _scrollController.position.maxScrollExtent;
      final peekTarget = (base + 36).clamp(0.0, maxExt);
      await _scrollController.animateTo(
        peekTarget,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
      if (!mounted || !_scrollController.hasClients) return;
      await _scrollController.animateTo(
        base,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    const totalDays = _rangeRadius * 2 + 1;

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.xs, vertical: AppSizes.xs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Left Arrow (<) - Move date backward
              _buildNavArrow(
                icon: Icons.chevron_left_rounded,
                tooltip: 'আগের দিন',
                onTap: () => widget.onDateSelected(
                    widget.selectedDate.subtract(const Duration(days: 1))),
                onLongPress: () => widget.onDateSelected(
                    widget.selectedDate.subtract(const Duration(days: 5))),
              ),
              const SizedBox(width: 4),

              // Horizontally scrollable Day Strip with edge fade mask
              Expanded(
                child: SizedBox(
                  height: 66,
                  child: ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.transparent,
                          Colors.white,
                          Colors.white,
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.05, 0.95, 1.0],
                      ).createShader(bounds);
                    },
                    blendMode: BlendMode.dstIn,
                    child: ListView.builder(
                      controller: _scrollController,
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      itemCount: totalDays,
                      itemExtent: _itemExtent,
                      itemBuilder: (context, index) {
                        final date = _anchorDate
                            .add(Duration(days: index - _rangeRadius));
                        final isSelected =
                            AppDateUtils.isSameDay(date, widget.selectedDate);
                        final isToday = AppDateUtils.isToday(date);
                        final dayName = AppDateUtils.formatDayNameBn(date);

                        return GestureDetector(
                          onTap: () => widget.onDateSelected(date),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.symmetric(
                                horizontal: _itemMargin),
                            padding: const EdgeInsets.symmetric(
                                vertical: 4, horizontal: 2),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.white
                                    : (isToday
                                        ? Colors.white.withOpacity(0.75)
                                        : Colors.white.withOpacity(0.22)),
                                width: isSelected ? 1.5 : 1.0,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        dayName,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          color: isSelected
                                              ? AppColors.primary
                                              : Colors.white.withOpacity(0.9),
                                        ),
                                      ),
                                      if (isToday && !isSelected) ...[
                                        const SizedBox(width: 2),
                                        Container(
                                          width: 4,
                                          height: 4,
                                          decoration: const BoxDecoration(
                                            color: Colors.amberAccent,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${date.day}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: isSelected
                                          ? AppColors.primary
                                          : Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 4),
              // Right Arrow (>) - Move date forward
              _buildNavArrow(
                icon: Icons.chevron_right_rounded,
                tooltip: 'পরের দিন',
                onTap: () => widget.onDateSelected(
                    widget.selectedDate.add(const Duration(days: 1))),
                onLongPress: () => widget.onDateSelected(
                    widget.selectedDate.add(const Duration(days: 5))),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.swipe_rounded,
                  size: 11, color: Colors.white.withOpacity(0.65)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  'তারিখ দেখতে ডানে-বামে স্ক্রল করুন',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withOpacity(0.65),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavArrow({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    required VoidCallback onLongPress,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            width: 30,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(
                color: Colors.white.withOpacity(0.28),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}
