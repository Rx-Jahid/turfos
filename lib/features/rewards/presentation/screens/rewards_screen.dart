import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../customers/data/models/customer_model.dart';
import '../../../customers/data/repositories/customer_repository.dart';
import '../../data/models/reward_models.dart';
import '../providers/rewards_provider.dart';
import '../widgets/close_cycle_dialog.dart';

class RewardsScreen extends ConsumerStatefulWidget {
  const RewardsScreen({super.key});

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen> {
  final _searchController = TextEditingController();
  int _tabIndex = 0; // 0: র‍্যাঙ্কিং ও রিওয়ার্ড, 1: সাইকেল উইনার ট্র্যাকার

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allCustomers = ref.watch(cycleLeaderboardProvider);
    final query = _searchController.text.trim().toLowerCase();
    final filteredCustomers = query.isEmpty
        ? allCustomers
        : allCustomers
            .where((c) =>
                c.name.toLowerCase().contains(query) ||
                c.phone.toLowerCase().contains(query) ||
                '${c.rank}' == query)
            .toList();

    final topTen = filteredCustomers.where((c) => c.rank <= 10).toList();
    final others = filteredCustomers.where((c) => c.rank > 10).toList();

    final rewardsState = ref.watch(rewardsStateProvider);
    final isLoading = ref.watch(rewardsLoadingProvider);
    final activeCycle = ref.read(rewardsStateProvider.notifier).activeCycle;
    final allCycles = rewardsState.cycles;
    final records = rewardsState.records;
    final currentCycleRewards =
        records.where((r) => r.cycleNumber == activeCycle.cycleNumber).toList();
    final rewardedCustomerKeys = currentCycleRewards.map((r) {
      final norm = CustomerRepository.normalizePhone(r.customerPhone);
      return norm.isNotEmpty
          ? 'p:$norm'
          : 'n:${r.customerName.trim().toLowerCase()}';
    }).toSet();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.rewards),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        foregroundColor: Colors.white,
      ),
      body: isLoading && records.isEmpty && allCycles.length <= 1
          ? const LoadingWidget()
          : Column(
              children: [
                // Top Tab Switcher
                Container(
                  margin: const EdgeInsets.fromLTRB(
                      AppSizes.lg, AppSizes.md, AppSizes.lg, 0),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      _topTab(0, 'র‍্যাঙ্কিং ও রিওয়ার্ড'),
                      _topTab(1, 'সাইকেল উইনার ট্র্যাকার'),
                    ],
                  ),
                ),

                Expanded(
                  child: _tabIndex == 0
                      ? _buildRankingTab(
                          allCustomers: allCustomers,
                          filteredCustomers: filteredCustomers,
                          topTen: topTen,
                          others: others,
                          activeCycle: activeCycle,
                          currentCycleRewards: currentCycleRewards,
                          rewardedCustomerKeys: rewardedCustomerKeys,
                        )
                      : _buildWinnerTrackerTab(
                          allCycles: allCycles,
                          records: records,
                        ),
                ),
              ],
            ),
    );
  }

  Widget _topTab(int idx, String label) {
    final selected = _tabIndex == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.greenGradient : null,
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRankingTab({
    required List<CustomerModel> allCustomers,
    required List<CustomerModel> filteredCustomers,
    required List<CustomerModel> topTen,
    required List<CustomerModel> others,
    required RewardCycleModel activeCycle,
    required List<RewardRecordModel> currentCycleRewards,
    required Set<String> rewardedCustomerKeys,
  }) {
    return ListView(
      padding: const EdgeInsets.all(AppSizes.lg),
      children: [
        // Current Active Cycle Card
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'সাইকেল #${activeCycle.cycleNumber}',
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.paidBg,
                      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.circle, size: 6, color: AppColors.paidFg),
                        SizedBox(width: 4),
                        Text('চলমান',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.paidFg)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${DateFormat('d MMM yyyy').format(activeCycle.startDate)} – ${DateFormat('d MMM yyyy').format(activeCycle.endDate)} · ${activeCycle.daysRemaining} দিন বাকি',
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 2),
              const Text(
                'নিয়ম: সবচেয়ে বেশি বুকিং করা কাস্টমার বিজয়ী',
                style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: currentCycleRewards.isNotEmpty
                      ? AppColors.paidBg
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(
                    color: currentCycleRewards.isNotEmpty
                        ? AppColors.paidBorder
                        : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      currentCycleRewards.isNotEmpty
                          ? Icons.check_circle_rounded
                          : Icons.info_outline_rounded,
                      size: 16,
                      color: currentCycleRewards.isNotEmpty
                          ? AppColors.paidFg
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        currentCycleRewards.isNotEmpty
                            ? 'এই সাইকেলে রিওয়ার্ড পেয়েছেন: ${rewardedCustomerKeys.length} জন (মোট ${currentCycleRewards.length}টি রিওয়ার্ড)'
                            : 'এই সাইকেলে এখনো কাউকে রিওয়ার্ড দেওয়া হয়নি',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: currentCycleRewards.isNotEmpty
                              ? AppColors.paidFg
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
              Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.winnerBg.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(color: AppColors.winnerBorder),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.sports_soccer_rounded,
                            size: 16, color: AppColors.winnerFg),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'সাইকেল শেষে ফ্রি স্লট: সাইকেল শেষে শীর্ষ বিজয়ীর জন্য ফ্রি স্লট',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.winnerFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.emoji_events_rounded,
                            size: 16, color: AppColors.winnerFg),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'বছর শেষে ফ্রি স্লট: বছর শেষে শীর্ষ কাস্টমারদের বিশেষ ফ্রি স্লট পুরস্কার',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.winnerFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.lg),

        // Full Ranking Header + Count
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'এখনকার পূর্ণাঙ্গ র‍্যাঙ্কিং',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              ),
              child: Text(
                'মোট ${allCustomers.length} জন',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.sm),

        // Search Bar
        if (allCustomers.isNotEmpty) ...[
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
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  filled: false,
                  hintText: 'নাম বা নম্বর দিয়ে র‍্যাঙ্কিং খুঁজুন...',
                  prefixIcon: const Icon(Icons.search_rounded,
                      size: 20, color: AppColors.textTertiary),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded,
                              size: 18, color: AppColors.textTertiary),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.md),
        ],

        if (filteredCustomers.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSizes.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              allCustomers.isEmpty
                  ? 'এখনো কোনো কাস্টমার নেই'
                  : 'খোঁজা কাস্টমার পাওয়া যায়নি',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          )
        else ...[
          if (topTen.isNotEmpty) ...[
            Row(
              children: [
                const Icon(Icons.emoji_events_rounded,
                    size: 16, color: Color(0xFFB78103)),
                const SizedBox(width: 6),
                Text(
                  'টপ ১০ লিডারবোর্ড (${topTen.length})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF8A5300),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.xs),
            ...topTen.map((c) => _buildRankCard(
                  c,
                  isTopTen: true,
                  cycleRewards: _rewardsForCustomer(c, currentCycleRewards),
                )),
          ],
          if (others.isNotEmpty) ...[
            const SizedBox(height: AppSizes.md),
            Text(
              'অন্যান্য র‍্যাঙ্কিং (#১১+ · ${others.length} জন)',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSizes.xs),
            ...others.map((c) => _buildRankCard(
                  c,
                  isTopTen: false,
                  cycleRewards: _rewardsForCustomer(c, currentCycleRewards),
                )),
          ],
        ],
        const SizedBox(height: AppSizes.md),

        OutlinedButton(
          onPressed: () => CloseCycleDialog.show(context),
          child: const Text(AppStrings.closeCycle),
        ),
        const SizedBox(height: AppSizes.xl),
      ],
    );
  }

  Widget _buildWinnerTrackerTab({
    required List<RewardCycleModel> allCycles,
    required List<RewardRecordModel> records,
  }) {
    return ListView(
      padding: const EdgeInsets.all(AppSizes.lg),
      children: [
        const Text(
          'কোন সাইকেলের বিজয়ী কে (পূর্ণাঙ্গ ট্র্যাকার)',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'প্রতিটি সাইকেলে কাকে ফ্রি স্লট বা গিফট দেওয়া হয়েছে তার সম্পূর্ণ হিসাব',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSizes.md),
        ...allCycles.map((cycle) {
          final cycleRecords =
              records.where((r) => r.cycleNumber == cycle.cycleNumber).toList();

          return Container(
            margin: const EdgeInsets.only(bottom: AppSizes.md),
            padding: const EdgeInsets.all(AppSizes.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              border: Border.all(
                color: cycle.isActive ? AppColors.primary : AppColors.border,
                width: cycle.isActive ? 1.4 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'সাইকেল #${cycle.cycleNumber}',
                      style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: cycle.isActive
                            ? AppColors.paidBg
                            : AppColors.background,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusFull),
                      ),
                      child: Text(
                        cycle.isActive ? 'চলমান' : 'সম্পন্ন',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: cycle.isActive
                              ? AppColors.paidFg
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${DateFormat('d MMM yyyy').format(cycle.startDate)} – ${DateFormat('d MMM yyyy').format(cycle.endDate)}',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
                if (cycle.winnerName != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.emoji_events_rounded,
                          size: 16, color: Color(0xFFB45309)),
                      const SizedBox(width: 6),
                      Text(
                        'সাইকেল বিজয়ী: ${cycle.winnerName}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),
                ],
                if (cycle.closedReason != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'মন্তব্য: ${cycle.closedReason}',
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.textTertiary),
                  ),
                ],
                const Divider(height: 18),
                if (cycleRecords.isEmpty)
                  const Text(
                    'এই সাইকেলে কোনো রিওয়ার্ড রেকর্ড নেই',
                    style:
                        TextStyle(fontSize: 12, color: AppColors.textTertiary),
                  )
                else
                  ...cycleRecords.map((r) {
                    final isSlot = r.type == 'free_slot';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.winnerBg.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(color: AppColors.winnerBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSlot
                                ? Icons.sports_soccer_rounded
                                : Icons.card_giftcard_rounded,
                            size: 18,
                            color: AppColors.winnerFg,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${r.customerName} (র‍্যাংক #${r.rank} · ${r.bookingsCount} বুকিং)',
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '${r.description} · ${DateFormat('d MMM yyyy').format(r.date)}',
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'মুছে ফেলুন',
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.delete_outline_rounded,
                                size: 18, color: AppColors.textTertiary),
                            onPressed: () => _confirmDeleteReward(r),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          );
        }),
      ],
    );
  }

  List<RewardRecordModel> _rewardsForCustomer(
    CustomerModel c,
    List<RewardRecordModel> cycleRewards,
  ) {
    final cPhone = CustomerRepository.normalizePhone(c.phone);
    final cName = c.name.trim().toLowerCase();
    return cycleRewards.where((r) {
      final rPhone = CustomerRepository.normalizePhone(r.customerPhone);
      if (cPhone.isNotEmpty && rPhone.isNotEmpty) {
        return cPhone == rPhone;
      }
      return r.customerName.trim().toLowerCase() == cName;
    }).toList();
  }

  Future<void> _confirmDeleteReward(RewardRecordModel r) async {
    final online = await ConnectivityService.ensureOnline(context);
    if (!online || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('রিওয়ার্ড রেকর্ড মুছবেন?'),
        content: Text(
            '${r.customerName}-এর "${r.description}" রিওয়ার্ড রেকর্ডটি মুছে ফেলা হবে।'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC62828)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('মুছে ফেলুন'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(rewardsStateProvider.notifier).deleteRewardRecord(r.id);
  }

  Widget _buildRankCard(
    CustomerModel c, {
    required bool isTopTen,
    List<RewardRecordModel> cycleRewards = const [],
  }) {
    final isRewarded = cycleRewards.isNotEmpty;
    final latestReward = isRewarded ? cycleRewards.first : null;
    final initial =
        c.name.trim().isNotEmpty ? c.name.trim().substring(0, 1) : '?';
    final isTopThree = c.rank <= 3;

    Color rankBadgeBg;
    Color rankBadgeFg;
    Color cardBg;
    Color cardBorder;

    if (c.rank == 1) {
      rankBadgeBg = const Color(0xFFFEF3C7);
      rankBadgeFg = const Color(0xFFB45309);
      cardBg = const Color(0xFFFFFBEB);
      cardBorder = const Color(0xFFFDE68A);
    } else if (c.rank == 2) {
      rankBadgeBg = const Color(0xFFF1F5F9);
      rankBadgeFg = const Color(0xFF475569);
      cardBg = const Color(0xFFFAFBFD);
      cardBorder = const Color(0xFFCBD5E1);
    } else if (c.rank == 3) {
      rankBadgeBg = const Color(0xFFFFEDD5);
      rankBadgeFg = const Color(0xFFC2410C);
      cardBg = const Color(0xFFFFF7ED);
      cardBorder = const Color(0xFFFED7AA);
    } else if (isTopTen) {
      rankBadgeBg = const Color(0xFFE8F5E9);
      rankBadgeFg = AppColors.primary;
      cardBg = AppColors.surface;
      cardBorder = AppColors.primary.withOpacity(0.35);
    } else {
      rankBadgeBg = AppColors.background;
      rankBadgeFg = AppColors.textSecondary;
      cardBg = AppColors.surface;
      cardBorder = AppColors.border;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: cardBorder,
          width: isTopThree ? 1.4 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: rankBadgeBg,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: Text(
              '#${c.rank}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: rankBadgeFg,
              ),
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 17,
            backgroundColor: const Color(0xFFE8F5E9),
            child: Text(
              initial,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        c.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (isRewarded) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.paidBg,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusFull),
                        ),
                        child: Text(
                          latestReward?.type == 'free_slot'
                              ? '✓ ফ্রি স্লট'
                              : '✓ গিফট দেওয়া হয়েছে',
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.paidFg,
                          ),
                        ),
                      ),
                    ] else if (isTopTen) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: isTopThree
                              ? const Color(0xFFFEF3C7)
                              : const Color(0xFFE8F5E9),
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusFull),
                        ),
                        child: Text(
                          isTopThree ? 'শীর্ষ ৩' : 'টপ ১০',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: isTopThree
                                ? const Color(0xFFB45309)
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  isRewarded && latestReward != null
                      ? '${c.totalBookings} বুকিং · ${latestReward.description}'
                      : '${c.totalBookings} বুকিং · ${CurrencyFormatter.format(c.totalPaid)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12,
                      color: isRewarded
                          ? AppColors.paidFg
                          : AppColors.textSecondary,
                      fontWeight:
                          isRewarded ? FontWeight.w600 : FontWeight.normal),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          isRewarded
              ? OutlinedButton(
                  onPressed: () => context.pushNamed(
                    RouteNames.giveReward,
                    extra: {
                      'customerName': c.name,
                      'rank': c.rank,
                      'bookings': c.totalBookings,
                    },
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(78, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    side: const BorderSide(color: AppColors.paidBorder),
                  ),
                  child: const Text('আরও দিন',
                      style:
                          TextStyle(fontSize: 11.5, color: AppColors.paidFg)),
                )
              : ElevatedButton(
                  onPressed: () => context.pushNamed(
                    RouteNames.giveReward,
                    extra: {
                      'customerName': c.name,
                      'rank': c.rank,
                      'bookings': c.totalBookings,
                    },
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(84, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text('রিওয়ার্ড দিন',
                      style: TextStyle(fontSize: 11.5)),
                ),
        ],
      ),
    );
  }
}
