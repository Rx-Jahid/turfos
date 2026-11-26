import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/liquid_glass_container.dart';
import '../../../../shared/widgets/turf_header_background.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _tabIndex = 2; // 0: দৈনিক, 1: সাপ্তাহিক, 2: মাসিক

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LiquidGlassBackground(
        child: Column(
          children: [
          // Top Lush Turf Stadium Header
          TurfHeaderBackground(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.lg),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: TurfHeaderBrandTitle(
                                pageTitle: AppStrings.reports,
                              ),
                            ),
                            const SizedBox(width: AppSizes.sm),
                            GestureDetector(
                              onTap: () => context.pushNamed(RouteNames.notifications),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.18),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
                                  ),
                                  Positioned(
                                    right: -2,
                                    top: -2,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFE53935),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Text(
                                        '6',
                                        style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),

                        // Tabs [দৈনিক | সাপ্তাহিক | মাসিক]
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              _tabButton(0, AppStrings.daily),
                              _tabButton(1, AppStrings.weekly),
                              _tabButton(2, AppStrings.monthly),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),

            // Scrollable Content
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.lg, AppSizes.lg, 96),
                children: [
                  // Month navigation
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.chevron_left_rounded),
                      Text(
                        'নভেম্বর ২০২৬',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
                      ),
                      Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                  const SizedBox(height: AppSizes.md),

                  // Calendar Heatmap Grid (Page 6)
                  _buildHeatmapGrid(),
                  const SizedBox(height: AppSizes.sm),

                  // Heatmap Legend (কম -> বেশি)
                  Row(
                    children: [
                      const Text('কম', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(width: 8),
                      _legendBox(const Color(0xFFE8F5E9)),
                      const SizedBox(width: 4),
                      _legendBox(const Color(0xFFA5D6A7)),
                      const SizedBox(width: 4),
                      _legendBox(const Color(0xFF66BB6A)),
                      const SizedBox(width: 4),
                      _legendBox(const Color(0xFF2E7D32)),
                      const SizedBox(width: 8),
                      const Text('বেশি', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: AppSizes.lg),

                  // Total Summary Cards (Page 6)
                  Row(
                    children: [
                      _summaryCard(AppStrings.totalIncome, 192400, AppColors.primary),
                      const SizedBox(width: AppSizes.sm),
                      _summaryCard(AppStrings.totalExpense, 28600, const Color(0xFFC62828)),
                      const SizedBox(width: AppSizes.sm),
                      _summaryCard(AppStrings.netProfitLabel, 163800, AppColors.primaryDark),
                    ],
                  ),
                  const SizedBox(height: AppSizes.lg),

                  // Slot Utilization Card (Page 6)
                  Container(
                    padding: const EdgeInsets.all(AppSizes.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          AppStrings.slotUtilization,
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink),
                        ),
                        const SizedBox(height: AppSizes.md),
                        _utilizationRow(AppStrings.morning, 0.58, '58%'),
                        const SizedBox(height: 10),
                        _utilizationRow(AppStrings.midday, 0.44, '44%'),
                        const SizedBox(height: 10),
                        _utilizationRow(AppStrings.night, 0.91, '91%'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(int index, String label) {
    final isSelected = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isSelected ? AppColors.primary : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _legendBox(Color color) {
    return Container(
      width: 20,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeatmapGrid() {
    const days = ['রবি', 'সোম', 'মঙ্গল', 'বুধ', 'বৃহ', 'শুক্র', 'শনি'];
    final amounts = [
      '2.5k', '5.2k', '7.0k', '5.5k', '3.0k', '9.5k', '10.5k',
      '4.8k', '5.2k', '6.0k', '7.2k', '5.5k', '8.8k', '10.0k',
      '3.0k', '4.5k', '6.8k', '5.2k', '7.5k', '9.0k', '10.5k',
      '4.7k', '5.0k', '6.5k', '7.8k', '6.0k', '9.8k', '10.2k',
      '5.0k', '6.2k',
    ];

    return Column(
      children: [
        Row(
          children: days.map((d) {
            return Expanded(
              child: Center(
                child: Text(
                  d,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
            childAspectRatio: 0.82,
          ),
          itemCount: 30,
          itemBuilder: (context, i) {
            final val = amounts[i];
            final numVal = double.tryParse(val.replaceAll('k', '')) ?? 0;
            Color bgColor = const Color(0xFFE8F5E9);
            if (numVal > 9) {
              bgColor = const Color(0xFF1B5E20);
            } else if (numVal > 6) {
              bgColor = const Color(0xFF43A047);
            } else if (numVal > 4) {
              bgColor = const Color(0xFF81C784);
            }
            final isLight = numVal > 6;

            return Container(
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                border: i == 21
                    ? Border.all(color: const Color(0xFFFFB300), width: 2)
                    : null,
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          color: isLight ? Colors.white : AppColors.ink,
                        ),
                      ),
                      Text(
                        val,
                        style: TextStyle(
                          fontSize: 9,
                          height: 1.1,
                          color: isLight ? Colors.white70 : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _summaryCard(String title, double amount, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text(
              CurrencyFormatter.format(amount),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _utilizationRow(String period, double progress, String percentLabel) {
    return Row(
      children: [
        SizedBox(
          width: 45,
          child: Text(
            period,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.background,
              color: AppColors.primary,
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: AppSizes.md),
        Text(
          percentLabel,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
      ],
    );
  }
}
