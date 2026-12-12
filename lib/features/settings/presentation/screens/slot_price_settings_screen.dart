import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/slot_config.dart';
import '../../../../core/enums/slot_period.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../booking/presentation/providers/booking_provider.dart';

class SlotPriceSettingsScreen extends ConsumerWidget {
  const SlotPriceSettingsScreen({super.key});

  TimeOfDay _parseTimeOfDay(String formatted, TimeOfDay fallback) {
    try {
      final dt = DateFormat('hh:mm a').parseStrict(formatted.trim());
      return TimeOfDay(hour: dt.hour, minute: dt.minute);
    } catch (_) {
      return fallback;
    }
  }

  String _formatTimeOfDay(TimeOfDay tod) {
    final dt = DateTime(2026, 1, 1, tod.hour, tod.minute);
    return DateFormat('hh:mm a').format(dt);
  }

  Future<void> _openSlotDialog(
    BuildContext context,
    WidgetRef ref, {
    SlotDefinition? existingSlot,
  }) async {
    final isNew = existingSlot == null;
    SlotPeriod selectedPeriod = existingSlot?.period ?? SlotPeriod.morning;
    TimeOfDay startTod = existingSlot != null
        ? _parseTimeOfDay(
            existingSlot.startTime,
            const TimeOfDay(hour: 6, minute: 0),
          )
        : const TimeOfDay(hour: 6, minute: 0);
    TimeOfDay endTod = existingSlot != null
        ? _parseTimeOfDay(
            existingSlot.endTime,
            const TimeOfDay(hour: 7, minute: 30),
          )
        : const TimeOfDay(hour: 7, minute: 30);
    final priceController = TextEditingController(
      text: (existingSlot?.defaultPrice ?? 2500).toInt().toString(),
    );
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(isNew ? 'নতুন স্লট যোগ করুন' : 'স্লট ও সময় পরিবর্তন'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'সময়কাল',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: SlotPeriod.values.map((p) {
                    final active = selectedPeriod == p;
                    return ChoiceChip(
                      label: Text(p.label),
                      selected: active,
                      onSelected: isSaving
                          ? null
                          : (_) => setDialogState(() => selectedPeriod = p),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSizes.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isSaving
                            ? null
                            : () async {
                                final picked = await showTimePicker(
                                  context: ctx,
                                  initialTime: startTod,
                                );
                                if (picked != null) {
                                  setDialogState(() => startTod = picked);
                                }
                              },
                        icon: const Icon(Icons.access_time_rounded, size: 16),
                        label: Text(
                          _formatTimeOfDay(startTod),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Text('–'),
                    ),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isSaving
                            ? null
                            : () async {
                                final picked = await showTimePicker(
                                  context: ctx,
                                  initialTime: endTod,
                                );
                                if (picked != null) {
                                  setDialogState(() => endTod = picked);
                                }
                              },
                        icon: const Icon(Icons.access_time_rounded, size: 16),
                        label: Text(
                          _formatTimeOfDay(endTod),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.md),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'স্লট মূল্য (৳)',
                    prefixText: '৳ ',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      final newPrice =
                          double.tryParse(priceController.text.trim()) ?? -1;
                      if (newPrice <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('অনুগ্রহ করে সঠিক মূল্য লিখুন'),
                          ),
                        );
                        return;
                      }
                      final online =
                          await ConnectivityService.ensureOnline(ctx);
                      if (!online || !ctx.mounted) return;
                      setDialogState(() => isSaving = true);
                      final startStr = _formatTimeOfDay(startTod);
                      final endStr = _formatTimeOfDay(endTod);
                      try {
                        final notifier = ref.read(slotsListProvider.notifier);
                        if (isNew) {
                          await notifier.addSlot(
                            startTime: startStr,
                            endTime: endStr,
                            defaultPrice: newPrice,
                            period: selectedPeriod,
                          );
                        } else {
                          await notifier.updateSlot(
                            existingSlot.index,
                            startTime: startStr,
                            endTime: endStr,
                            defaultPrice: newPrice,
                            period: selectedPeriod,
                          );
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isNew
                                    ? 'নতুন স্লট Firebase-এ যোগ হয়েছে'
                                    : 'স্লট ও সময় Firebase-এ আপডেট হয়েছে',
                              ),
                            ),
                          );
                        }
                      } catch (e) {
                        if (ctx.mounted) {
                          setDialogState(() => isSaving = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('সেভ ব্যর্থ হয়েছে: $e')),
                          );
                        }
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(AppStrings.save),
            ),
          ],
        ),
      ),
    );
    priceController.dispose();
  }

  Future<void> _confirmDeleteSlot(
    BuildContext context,
    WidgetRef ref,
    SlotDefinition slot,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('স্লট ডিলিট করবেন?'),
        content: Text('${slot.timeRange} স্লটটি তালিকা থেকে সরানো হবে।'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ডিলিট'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(slotsListProvider.notifier).deleteSlot(slot.index);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('স্লট Firebase থেকে ডিলিট হয়েছে')),
        );
      }
    }
  }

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
        actions: [
          IconButton(
            tooltip: 'ডিফল্ট স্লটে ফেরত নিন',
            icon: const Icon(Icons.restore_rounded),
            onPressed: () async {
              try {
                await ref.read(slotsListProvider.notifier).resetDefaults();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ডিফল্ট স্লট ও মূল্য Firebase-এ রিসেট হয়েছে'),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('রিসেট ব্যর্থ হয়েছে: $e')),
                  );
                }
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openSlotDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('নতুন স্লট'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.lg,
          AppSizes.lg,
          AppSizes.lg,
          96,
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSizes.md),
            margin: const EdgeInsets.only(bottom: AppSizes.sm),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'মোট স্লট: ${slots.length}টি',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const Text(
                  'ট্যাপ করে সময় ও মূল্য বদলান',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          _periodGroup(context, ref, SlotPeriod.morning, slots),
          _periodGroup(context, ref, SlotPeriod.midday, slots),
          _periodGroup(context, ref, SlotPeriod.night, slots),
        ],
      ),
    );
  }

  Widget _periodGroup(
    BuildContext context,
    WidgetRef ref,
    SlotPeriod period,
    List<SlotDefinition> slots,
  ) {
    final filtered = slots.where((s) => s.period == period).toList();
    if (filtered.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: '${period.label} (${filtered.length}টি)'),
        ...filtered.map((s) {
          return Container(
            margin: const EdgeInsets.symmetric(
              horizontal: AppSizes.lg,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                onTap: () => _openSlotDialog(context, ref, existingSlot: s),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.md,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.timeRange,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(s.defaultPrice),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: AppColors.textTertiary,
                      ),
                      if (slots.length > 1) ...[
                        const SizedBox(width: 4),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: AppColors.danger,
                          ),
                          onPressed: () => _confirmDeleteSlot(context, ref, s),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
