import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';

class CloseCycleDialog extends StatefulWidget {
  const CloseCycleDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl)),
      ),
      builder: (ctx) => const CloseCycleDialog(),
    );
  }

  @override
  State<CloseCycleDialog> createState() => _CloseCycleDialogState();
}

class _CloseCycleDialogState extends State<CloseCycleDialog> {
  int _mode = 1; // 0: রিওয়ার্ড দিয়ে বন্ধ, 1: রিওয়ার্ড ছাড়াই বন্ধ
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              const Text(
                'সাইকেল #৩ বন্ধ করবেন?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
              ),
              const SizedBox(height: 4),
              const Text(
                'বন্ধ করলে এই সাইকেলের গণনা শেষ হবে।',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSizes.lg),

              _optionCard(
                0,
                'রিওয়ার্ড দিয়ে বন্ধ',
                'আগে বিজয়ীকে স্লট / গিফট দিতে হবে',
              ),
              const SizedBox(height: 8),
              _optionCard(
                1,
                'রিওয়ার্ড ছাড়াই বন্ধ',
                'কাউকে কিছু না দিয়ে সাইকেল শেষ',
              ),
              const SizedBox(height: AppSizes.md),

              const Text('কারণ (ঐচ্ছিক)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _reasonController,
                decoration: const InputDecoration(
                  hintText: 'যেমন: এই বছর রিওয়ার্ড নেই',
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: AppSizes.md),

              Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: const Text(
                  'নতুন সাইকেল #৪ চালু হবে ১ জানু ২০২৭ থেকে, গণনা ০ থেকে শুরু।',
                  style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: AppSizes.lg),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('বাতিল'),
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('বন্ধ করে নতুন শুরু করুন'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _optionCard(int index, String title, String subtitle) {
    final isSelected = _mode == index;
    return GestureDetector(
      onTap: () => setState(() => _mode = index),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF3CD) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: isSelected ? const Color(0xFF856404) : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? const Color(0xFF856404) : AppColors.textTertiary,
              size: 20,
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
