import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/liquid_glass_container.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/notification_bell_button.dart';
import '../../../../shared/widgets/turf_header_background.dart';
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

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customersListProvider);
    final isLoading = ref.watch(customersLoadingProvider);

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
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: TurfHeaderBrandTitle(
                          pageTitle: AppStrings.customerTitle,
                        ),
                      ),
                      SizedBox(width: AppSizes.sm),
                      NotificationBellButton(backgroundOpacity: 0.15),
                    ],
                  ),
                  const SizedBox(height: AppSizes.md),

                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          filled: false,
                          hintText: AppStrings.searchCustomer,
                          prefixIcon: Icon(Icons.search_rounded, color: AppColors.textTertiary),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                margin: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.md, AppSizes.lg, AppSizes.xs),
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.winnerBg,
                  borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                  border: Border.all(color: AppColors.winnerBorder),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.emoji_events_outlined, color: AppColors.winnerFg, size: 26),
                    SizedBox(width: AppSizes.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.rewardBanner,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.winnerFg),
                          ),
                          Text(
                            '(২০২৬)',
                            style: TextStyle(fontSize: 12, color: AppColors.winnerFg),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: Color(0xFF8A5300)),
                  ],
                ),
              ),
            ),

            // Filter Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg, vertical: AppSizes.sm),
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
              child: isLoading
                  ? const LoadingWidget()
                  : customers.isEmpty
                      ? const Center(
                          child: Text(
                            'কোনো গ্রাহক পাওয়া যায়নি',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : ListView.builder(
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.xs, AppSizes.lg, 96),
                itemCount: customers.length,
                itemBuilder: (context, index) {
                  final c = customers[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Material(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                      child: ListTile(
                        onTap: () => context.pushNamed(RouteNames.customerProfile, pathParameters: {'id': c.id}),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      leading: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${c.rank}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFFB78103)),
                          ),
                          const SizedBox(width: 10),
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: const Color(0xFFE8F5E9),
                            child: Text(
                              c.name.substring(0, 1),
                              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                      title: Text(
                        c.name,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
                      ),
                      subtitle: Text(
                        c.phone,
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${c.totalBookings} বুকিং',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink),
                          ),
                          Text(
                            CurrencyFormatter.format(c.totalPaid),
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
            border: Border.all(color: isSelected ? Colors.transparent : AppColors.border),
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
