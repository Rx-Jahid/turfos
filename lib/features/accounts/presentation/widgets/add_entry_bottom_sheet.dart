import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/helpers.dart';
import '../../data/models/expense_model.dart';
import '../../data/models/quick_option_model.dart';
import '../providers/accounts_provider.dart';

class AddEntryBottomSheet extends ConsumerStatefulWidget {
  final bool isIncomeInitial;

  const AddEntryBottomSheet({super.key, required this.isIncomeInitial});

  static Future<void> show(BuildContext context,
      {required bool isIncomeInitial}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl)),
      ),
      builder: (ctx) => AddEntryBottomSheet(isIncomeInitial: isIncomeInitial),
    );
  }

  @override
  ConsumerState<AddEntryBottomSheet> createState() =>
      _AddEntryBottomSheetState();
}

class _AddEntryBottomSheetState extends ConsumerState<AddEntryBottomSheet> {
  late bool _isIncome;
  final _descController = TextEditingController();
  final _amountController = TextEditingController();
  bool _saveToQuick = false;
  String? _selectedChipName;

  @override
  void initState() {
    super.initState();
    _isIncome = widget.isIncomeInitial;
    _setInitialChip();
  }

  void _setInitialChip() {
    final options = ref
        .read(accountsRepositoryProvider)
        .getQuickOptions(isIncome: _isIncome);
    if (options.isNotEmpty) {
      final first = options.first;
      _selectedChipName = first.name;
      _descController.text = first.name;
      _amountController.text = first.defaultAmount.toInt().toString();
    }
  }

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quickOptions = ref
        .watch(accountsRepositoryProvider)
        .getQuickOptions(isIncome: _isIncome);
    final themeColor = _isIncome ? AppColors.primary : const Color(0xFFC62828);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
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

              // Segmented Switch [খরচ | অন্যান্য আয়] (Pages 14 & 15)
              Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _isIncome = false;
                            _setInitialChip();
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: !_isIncome
                                ? const Color(0xFFC62828)
                                : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusMd),
                          ),
                          child: Text(
                            AppStrings.expense,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: !_isIncome ? Colors.white : AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _isIncome = true;
                            _setInitialChip();
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _isIncome
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusMd),
                          ),
                          child: Text(
                            AppStrings.otherIncome,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _isIncome ? Colors.white : AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.lg),

              // Quick Pick Chips
              const Text(
                AppStrings.quickPick,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSizes.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: quickOptions.map((opt) {
                  final isSelected = _selectedChipName == opt.name;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedChipName = opt.name;
                        _descController.text = opt.name;
                        _amountController.text =
                            opt.defaultAmount.toInt().toString();
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? themeColor.withOpacity(0.12)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(
                          color: isSelected ? themeColor : AppColors.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            opt.name,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected ? themeColor : AppColors.ink,
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(opt.defaultAmount),
                            style: TextStyle(
                              fontSize: 11,
                              color: isSelected
                                  ? themeColor
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSizes.md),

              // Description
              const Text('বিবরণ',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),
              TextField(
                controller: _descController,
                decoration: const InputDecoration(
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
              ),
              const SizedBox(height: AppSizes.md),

              // Amount & Date
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('পরিমাণ (৳)',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('তারিখ',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusMd),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Text('আজ, 22 Nov',
                              style: TextStyle(
                                  fontSize: 14, color: AppColors.ink)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),

              // Save to quick options switch
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    AppStrings.saveToQuick,
                    style:
                        TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  Switch(
                    value: _saveToQuick,
                    activeColor: themeColor,
                    onChanged: (val) => setState(() => _saveToQuick = val),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.lg),

              // Save Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: themeColor),
                onPressed: () {
                  final amount = double.tryParse(_amountController.text) ?? 0;
                  final newEntry = ExpenseModel(
                    id: Helpers.generateId(),
                    description: _descController.text.trim().isEmpty
                        ? (_isIncome ? 'আয়' : 'খরচ')
                        : _descController.text.trim(),
                    amount: amount,
                    date: DateTime.now(),
                    isIncome: _isIncome,
                  );
                  ref.read(accountsEntriesProvider.notifier).addEntry(newEntry);
                  if (_saveToQuick && _descController.text.isNotEmpty) {
                    ref.read(accountsRepositoryProvider).addQuickOption(
                          QuickOptionModel(
                            id: Helpers.generateId(),
                            name: _descController.text.trim(),
                            defaultAmount: amount,
                            isIncome: _isIncome,
                          ),
                        );
                  }
                  Navigator.pop(context);
                },
                child: Text(_isIncome ? 'আয় সেভ করুন' : 'খরচ সেভ করুন'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
