import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/slot_config.dart';
import '../../../../core/enums/slot_period.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../booking/presentation/providers/booking_provider.dart';

class SlotPriceSettingsScreen extends ConsumerWidget {
  const SlotPriceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slots = ref.watch(slotsListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.slotPriceSettings),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.lg),
        children: [
          _periodGroup(SlotPeriod.morning, slots),
          _periodGroup(SlotPeriod.midday, slots),
          _periodGroup(SlotPeriod.night, slots),
        ],
      ),
    );
  }

  Widget _periodGroup(SlotPeriod period, List<SlotDefinition> slots) {
    final filtered = slots.where((s) => s.period == period).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: period.label),
        ...filtered.map((s) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: AppSizes.lg, vertical: 4),
            padding: const EdgeInsets.all(AppSizes.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(s.timeRange, style: const TextStyle(fontWeight: FontWeight.w600)),
                Row(
                  children: [
                    Text(
                      CurrencyFormatter.format(s.defaultPrice),
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.edit_outlined, size: 18, color: AppColors.textTertiary),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
