import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/utils/date_utils.dart';

class DayStrip extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const DayStrip({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    // 5-day dynamic window centered around selectedDate
    final days = List.generate(5, (index) {
      return selectedDate.add(Duration(days: index - 2));
    });

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm, vertical: AppSizes.xs),
      child: Row(
        children: [
          // Left Arrow (<) - Move date backward
          _buildNavArrow(
            icon: Icons.chevron_left_rounded,
            tooltip: 'আগের দিন',
            onTap: () => onDateSelected(selectedDate.subtract(const Duration(days: 1))),
            onLongPress: () => onDateSelected(selectedDate.subtract(const Duration(days: 5))),
          ),
          const SizedBox(width: 4),

          // 5 Day Cards with horizontal swipe gesture
          Expanded(
            child: GestureDetector(
              onHorizontalDragEnd: (details) {
                if (details.primaryVelocity != null) {
                  if (details.primaryVelocity! < -150) {
                    // Swiped Left -> Next day
                    onDateSelected(selectedDate.add(const Duration(days: 1)));
                  } else if (details.primaryVelocity! > 150) {
                    // Swiped Right -> Previous day
                    onDateSelected(selectedDate.subtract(const Duration(days: 1)));
                  }
                }
              },
              child: Row(
                children: days.map((date) {
                  final isSelected = AppDateUtils.isSameDay(date, selectedDate);
                  final isToday = AppDateUtils.isToday(date);
                  final dayName = AppDateUtils.formatDayNameBn(date);

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onDateSelected(date),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white
                              : Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? Colors.white
                                : (isToday
                                    ? Colors.white.withOpacity(0.7)
                                    : Colors.white.withOpacity(0.22)),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    dayName,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                      color: isSelected ? AppColors.primary : Colors.white.withOpacity(0.9),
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
                            ),
                            const SizedBox(height: 3),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${date.day}',
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected ? AppColors.primary : Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(width: 4),
          // Right Arrow (>) - Move date forward
          _buildNavArrow(
            icon: Icons.chevron_right_rounded,
            tooltip: 'পরের দিন',
            onTap: () => onDateSelected(selectedDate.add(const Duration(days: 1))),
            onLongPress: () => onDateSelected(selectedDate.add(const Duration(days: 5))),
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
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Center(
              child: Icon(
                icon,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
