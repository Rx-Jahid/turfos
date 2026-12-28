import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/services/phone_service.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/liquid_glass_container.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/notification_bell_button.dart';
import '../../../../shared/widgets/turf_header_background.dart';
import '../../../rewards/presentation/providers/rewards_provider.dart';
import '../../data/models/customer_model.dart';
import '../../data/repositories/customer_repository.dart';
import '../providers/customer_provider.dart';

class CustomerListScreen extends ConsumerStatefulWidget {
  const CustomerListScreen({super.key});

  @override
  ConsumerState<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends ConsumerState<CustomerListScreen> {
  int _selectedFilter = 0; // 0: মোট বুকিং, 1: মোট টাকা, 2: নিয়মিত, 3: নতুন
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CustomerModel> _applyFilterAndSearch(List<CustomerModel> all) {
    final query = _searchController.text.trim().toLowerCase();
    var list = all.where((c) {
      if (query.isNotEmpty) {
        final matchName = c.name.toLowerCase().contains(query);
        final matchPhone = c.phone.toLowerCase().contains(query);
        if (!matchName && !matchPhone) return false;
      }
      if (_selectedFilter == 2) {
        return c.isRegular || c.totalBookings >= 3;
      } else if (_selectedFilter == 3) {
        return !c.isRegular && c.totalBookings < 3;
      }
      return true;
    }).toList();

    if (_selectedFilter == 1) {
      list.sort((a, b) => b.totalPaid.compareTo(a.totalPaid));
    } else if (_selectedFilter == 3) {
      list.sort((a, b) => a.totalBookings.compareTo(b.totalBookings));
    } else {
      list.sort((a, b) => b.totalBookings.compareTo(a.totalBookings));
    }
    return list;
  }

  Future<void> _showAddCustomerSheet() async {
    final online = await ConnectivityService.ensureOnline(context);
    if (!online || !mounted) return;

    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isRegular = false;
    bool isSaving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSizes.xl,
                AppSizes.lg,
                AppSizes.xl,
                MediaQuery.of(ctx).viewInsets.bottom + AppSizes.xl,
              ),
              child: Form(
                key: formKey,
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
                    const SizedBox(height: AppSizes.md),
                    const Text(
                      'নতুন কাস্টমার যোগ করুন',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'কাস্টমারের নাম ও মোবাইল নম্বর দিন (ফায়ারবেজে সেভ হবে)',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSizes.lg),
                    TextFormField(
                      controller: nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: AppStrings.customerName,
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'কাস্টমারের নাম লিখুন';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSizes.md),
                    TextFormField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'মোবাইল নম্বর',
                        prefixIcon: Icon(Icons.phone_outlined),
                        hintText: '01XXXXXXXXX',
                      ),
                      validator: (v) {
                        final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                        if (digits.length < 10) {
                          return 'সঠিক মোবাইল নম্বর লিখুন';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSizes.sm),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: isRegular,
                      activeColor: AppColors.primary,
                      title: const Text(
                        'নিয়মিত কাস্টমার',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      onChanged: (v) => setSheetState(() => isRegular = v),
                    ),
                    const SizedBox(height: AppSizes.md),
                    ElevatedButton.icon(
                      onPressed: isSaving
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              final ok =
                                  await ConnectivityService.ensureOnline(ctx);
                              if (!ok) return;

                              setSheetState(() => isSaving = true);
                              try {
                                final name = nameCtrl.text.trim();
                                final phone = phoneCtrl.text.trim();
                                final normPhone =
                                    CustomerRepository.normalizePhone(phone);
                                final allCustomers =
                                    ref.read(customersListProvider);
                                CustomerModel? existing;
                                for (final c in allCustomers) {
                                  if (normPhone.isNotEmpty &&
                                      CustomerRepository.normalizePhone(
                                              c.phone) ==
                                          normPhone) {
                                    existing = c;
                                    break;
                                  }
                                }

                                final customer = CustomerModel(
                                  id: existing?.id ??
                                      (normPhone.isNotEmpty
                                          ? 'cust_$normPhone'
                                          : 'cust_${DateTime.now().millisecondsSinceEpoch}'),
                                  name: name,
                                  phone: phone,
                                  totalBookings: existing?.totalBookings ?? 0,
                                  totalPaid: existing?.totalPaid ?? 0,
                                  totalDiscount: existing?.totalDiscount ?? 0,
                                  discountBookingsCount:
                                      existing?.discountBookingsCount ?? 0,
                                  due: existing?.due ?? 0,
                                  rank: existing?.rank ??
                                      (allCustomers.length + 1),
                                  isRegular: isRegular ||
                                      (existing?.isRegular ?? false),
                                );

                                await ref
                                    .read(customerRepositoryProvider)
                                    .saveCustomer(customer);

                                if (ctx.mounted) Navigator.pop(ctx);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(existing != null
                                          ? 'কাস্টমারের তথ্য আপডেট হয়েছে'
                                          : 'নতুন কাস্টমার যোগ হয়েছে'),
                                      backgroundColor: AppColors.primary,
                                    ),
                                  );
                                }
                              } catch (e) {
                                setSheetState(() => isSaving = false);
                                if (ctx.mounted) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(
                                      content:
                                          Text('সেভ করতে সমস্যা হয়েছে: $e'),
                                      backgroundColor: const Color(0xFFC62828),
                                    ),
                                  );
                                }
                              }
                            },
                      icon: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.person_add_alt_1_rounded),
                      label: Text(isSaving ? 'সেভ হচ্ছে...' : 'সেভ করুন'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final allCustomers = ref.watch(customersListProvider);
    final customers = _applyFilterAndSearch(allCustomers);
    final isLoading = ref.watch(customersLoadingProvider);
    ref.watch(rewardsStateProvider);
    final activeCycle = ref.read(rewardsStateProvider.notifier).activeCycle;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 62),
        child: FloatingActionButton.extended(
          onPressed: _showAddCustomerSheet,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text(
            'নতুন কাস্টমার',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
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
                            pageTitle: AppStrings.customerTitle,
                          ),
                        ),
                        const SizedBox(width: AppSizes.sm),
                        GestureDetector(
                          onTap: _showAddCustomerSheet,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusSm),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.3)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.person_add_alt_1_rounded,
                                    color: Colors.white, size: 16),
                                SizedBox(width: 4),
                                Text(
                                  'যোগ করুন',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.sm),
                        const NotificationBellButton(backgroundOpacity: 0.15),
                      ],
                    ),
                    const SizedBox(height: AppSizes.md),

                    // Search Bar
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusFull),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusFull),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            filled: false,
                            hintText: AppStrings.searchCustomer,
                            prefixIcon: const Icon(Icons.search_rounded,
                                color: AppColors.textTertiary),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded,
                                        size: 18,
                                        color: AppColors.textTertiary),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Rewards Announcement Banner (Page 4)
            GestureDetector(
              onTap: () => context.pushNamed(RouteNames.rewards),
              child: Container(
                margin: const EdgeInsets.fromLTRB(
                    AppSizes.lg, AppSizes.md, AppSizes.lg, AppSizes.xs),
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.winnerBg,
                  borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                  border: Border.all(color: AppColors.winnerBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events_outlined,
                        color: AppColors.winnerFg, size: 26),
                    const SizedBox(width: AppSizes.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            AppStrings.rewardBanner,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.winnerFg),
                          ),
                          Text(
                            'সাইকেল #${activeCycle.cycleNumber} (${DateTime.now().year}) · পূর্ণাঙ্গ র‍্যাংকিং দেখুন',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.winnerFg),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Color(0xFF8A5300)),
                  ],
                ),
              ),
            ),

            // Filter Chips
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.lg, vertical: AppSizes.sm),
              child: Row(
                children: [
                  _filterChip(0, 'মোট বুকিং'),
                  const SizedBox(width: 8),
                  _filterChip(1, 'মোট টাকা'),
                  const SizedBox(width: 8),
                  _filterChip(2, 'নিয়মিত'),
                  const SizedBox(width: 8),
                  _filterChip(3, 'নতুন'),
                ],
              ),
            ),

            // Customer List Cards
            Expanded(
              child: isLoading && allCustomers.isEmpty
                  ? const LoadingWidget()
                  : customers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'কোনো গ্রাহক পাওয়া যায়নি',
                                style:
                                    TextStyle(color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: _showAddCustomerSheet,
                                icon:
                                    const Icon(Icons.person_add_alt_1_rounded),
                                label: const Text('নতুন কাস্টমার যোগ করুন'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics()),
                          padding: const EdgeInsets.fromLTRB(
                              AppSizes.lg, AppSizes.xs, AppSizes.lg, 140),
                          itemCount: customers.length,
                          itemBuilder: (context, index) {
                            final c = customers[index];
                            final initial = c.name.trim().isNotEmpty
                                ? c.name.trim().substring(0, 1)
                                : '?';
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusLg),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Material(
                                color: AppColors.surface,
                                borderRadius:
                                    BorderRadius.circular(AppSizes.radiusLg),
                                child: ListTile(
                                  onTap: () => context.pushNamed(
                                      RouteNames.customerProfile,
                                      pathParameters: {'id': c.id}),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 4),
                                  leading: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${c.rank}',
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFFB78103)),
                                      ),
                                      const SizedBox(width: 10),
                                      CircleAvatar(
                                        radius: 18,
                                        backgroundColor:
                                            const Color(0xFFE8F5E9),
                                        child: Text(
                                          initial,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primary),
                                        ),
                                      ),
                                    ],
                                  ),
                                  title: Text(
                                    c.name,
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink),
                                  ),
                                  subtitle: Text(
                                    c.phone.isNotEmpty
                                        ? c.phone
                                        : 'নম্বর দেওয়া হয়নি',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (c.phone.trim().isNotEmpty) ...[
                                        IconButton(
                                          tooltip: 'কল করুন',
                                          visualDensity: VisualDensity.compact,
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                              minWidth: 32, minHeight: 32),
                                          icon: const Icon(
                                            Icons.phone_outlined,
                                            size: 19,
                                            color: AppColors.primary,
                                          ),
                                          onPressed: () =>
                                              PhoneService.callNumber(
                                            context,
                                            c.phone,
                                            customerName: c.name,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'মেসেজ পাঠান',
                                          visualDensity: VisualDensity.compact,
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                              minWidth: 32, minHeight: 32),
                                          icon: const Icon(
                                            Icons.message_outlined,
                                            size: 18,
                                            color: AppColors.primaryBlue,
                                          ),
                                          onPressed: () => PhoneService.sendSms(
                                            context,
                                            c.phone,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                      ],
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            '${c.totalBookings} বুকিং',
                                            style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.ink),
                                          ),
                                          Text(
                                            CurrencyFormatter.format(
                                                c.totalPaid),
                                            style: const TextStyle(
                                                fontSize: 11.5,
                                                color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(int index, String label) {
    final isSelected = _selectedFilter == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilter = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? null : AppColors.surface,
            gradient: isSelected ? AppColors.greenGradient : null,
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            border: Border.all(
                color: isSelected ? Colors.transparent : AppColors.border),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
