import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';

class GiveRewardScreen extends StatefulWidget {
  final String customerName;
  final int rank;
  final int bookings;

  const GiveRewardScreen({
    super.key,
    required this.customerName,
    required this.rank,
    required this.bookings,
  });

  @override
  State<GiveRewardScreen> createState() => _GiveRewardScreenState();
}

class _GiveRewardScreenState extends State<GiveRewardScreen> {
  bool _isFreeSlotMode = true; // true = ফ্রি স্লট, false = গিফট
  int _selectedSlotRadio = 0;
  bool _showWinnerLabel = true;

  final _giftDescController = TextEditingController(text: 'জার্সি সেট + ট্রফি');
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _giftDescController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.giveReward),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Winner Card (Pages 18 & 19)
            Container(
              padding: const EdgeInsets.all(AppSizes.lg),
              decoration: BoxDecoration(
                color: AppColors.winnerBg,
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(color: AppColors.winnerBorder),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFFE8F5E9),
                    child: Text(
                      widget.customerName.substring(0, 1),
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.customerName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
                        ),
                        Text(
                          'সাইকেল #৩ · র‍্যাংক #${widget.rank} · ${widget.bookings} বুকিং',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF856404)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.emoji_events_outlined, color: Color(0xFF856404), size: 28),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.lg),

            // Segmented Switch [ফ্রি স্লট | গিফট]
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isFreeSlotMode = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _isFreeSlotMode ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        ),
                        child: Text(
                          AppStrings.freeSlot,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _isFreeSlotMode ? Colors.white : AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isFreeSlotMode = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !_isFreeSlotMode ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        ),
                        child: Text(
                          'গিফট',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: !_isFreeSlotMode ? Colors.white : AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.xl),

            if (_isFreeSlotMode) ...[
              // Free Slot Form (Page 18)
              const Text('তারিখ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('আগামীকাল, সোম 23 Nov', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    Icon(Icons.calendar_month_outlined, color: AppColors.textSecondary),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.lg),

              const Text('ফাঁকা স্লট বাছাই করুন', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              _slotRadioItem(0, '09:00 – 10:30 AM', 2300),
              _slotRadioItem(1, '12:00 – 01:30 PM', 2200),
              _slotRadioItem(2, '03:00 – 04:30 PM', 2500),
              const SizedBox(height: AppSizes.lg),

              // Winner / Gift Toggle Card
              Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'টাকার বদলে গিফট / উইনার দেখান',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        Switch(
                          value: _showWinnerLabel,
                          activeColor: AppColors.primary,
                          onChanged: (val) => setState(() => _showWinnerLabel = val),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'স্লটটি ${widget.customerName}-এর নামে বুক হবে, আয়ে যোগ হবে না (৳0)।',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.xl),

              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('ফ্রি স্লট রিওয়ার্ড হিসেবে বুক করা হয়েছে!')),
                  );
                  context.pop();
                },
                child: const Text('রিওয়ার্ড দিন ও স্লট বুক করুন'),
              ),
            ] else ...[
              // Gift Form (Page 19)
              const Text('গিফটের বিবরণ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _giftDescController,
                maxLines: 2,
                decoration: const InputDecoration(contentPadding: EdgeInsets.all(12)),
              ),
              const SizedBox(height: AppSizes.md),

              const Text('দ্রুত বাছাই', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Row(
                children: [
                  _giftChip('জার্সি'),
                  const SizedBox(width: 8),
                  _giftChip('ফুটবল'),
                  const SizedBox(width: 8),
                  _giftChip('ভাউচার'),
                  const SizedBox(width: 8),
                  _giftChip('ট্রফি'),
                ],
              ),
              const SizedBox(height: AppSizes.lg),

              const Text('দেওয়ার তারিখ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Text('আজ, 22 Nov 2026', style: TextStyle(fontSize: 14)),
              ),
              const SizedBox(height: AppSizes.md),

              const Text('নোট (ঐচ্ছিক)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  hintText: 'যেমন: হাতে হাতে দেওয়া হয়েছে',
                  contentPadding: EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: AppSizes.xl),

              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('গিফট দেওয়া হয়েছে বলে সেভ করা হয়েছে!')),
                  );
                  context.pop();
                },
                child: const Text('গিফট দেওয়া হয়েছে'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _slotRadioItem(int index, String time, double price) {
    final isSelected = _selectedSlotRadio == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedSlotRadio = index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.08) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? AppColors.primary : AppColors.textTertiary,
              size: 20,
            ),
            const SizedBox(width: AppSizes.md),
            Text(time, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const Spacer(),
            Text(
              '৳${price.toInt()}',
              style: const TextStyle(
                fontSize: 14,
                decoration: TextDecoration.lineThrough,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _giftChip(String label) {
    return Expanded(
      child: OutlinedButton(
        onPressed: () {
          setState(() {
            _giftDescController.text = label;
          });
        },
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 8),
          minimumSize: const Size(0, 36),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}
