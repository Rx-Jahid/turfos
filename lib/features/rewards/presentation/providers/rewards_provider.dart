import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums/booking_status.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../booking/data/models/booking_model.dart';
import '../../../booking/presentation/providers/booking_provider.dart';
import '../../../customers/data/models/customer_model.dart';
import '../../../customers/data/repositories/customer_repository.dart';
import '../../../customers/presentation/providers/customer_provider.dart';
import '../../data/models/reward_models.dart';
import '../../data/repositories/rewards_repository.dart';

final rewardsRepositoryProvider = Provider<RewardsRepository>((ref) {
  return RewardsRepository();
});

final rewardsLoadingProvider = StateProvider<bool>((ref) {
  return FirebaseService.isConfigured;
});

final rewardsStateProvider = StateNotifierProvider<
    RewardsNotifier,
    ({List<RewardCycleModel> cycles, List<RewardRecordModel> records})>((ref) {
  final repo = ref.watch(rewardsRepositoryProvider);
  return RewardsNotifier(ref, repo);
});

/// Computes customer rankings strictly for the currently active reward cycle.
/// When a cycle is closed and a new cycle starts, everyone resets to 0.
final cycleLeaderboardProvider = Provider<List<CustomerModel>>((ref) {
  final rewardsState = ref.watch(rewardsStateProvider);
  final allCustomers = ref.watch(customersListProvider);
  final allBookings = ref.watch(allBookingsProvider);

  RewardCycleModel activeCycle = RewardsRepository.defaultCycle();
  for (final c in rewardsState.cycles) {
    if (c.isActive) {
      activeCycle = c;
      break;
    }
  }

  final startDay = DateTime(
    activeCycle.startDate.year,
    activeCycle.startDate.month,
    activeCycle.startDate.day,
  );
  final endDay = DateTime(
    activeCycle.endDate.year,
    activeCycle.endDate.month,
    activeCycle.endDate.day,
  );
  final baselineSet = activeCycle.baselineBookingIds.toSet();

  String keyFor(String phone, String name) {
    final norm = CustomerRepository.normalizePhone(phone);
    if (norm.isNotEmpty) return 'p:$norm';
    return 'n:${name.trim().toLowerCase()}';
  }

  // Start every known customer at 0 for the current cycle
  final Map<String, CustomerModel> baseCustomers = {};
  for (final c in allCustomers) {
    final k = keyFor(c.phone, c.name);
    baseCustomers[k] = CustomerModel(
      id: c.id,
      name: c.name,
      phone: c.phone,
      totalBookings: 0,
      totalPaid: 0,
      totalDiscount: 0,
      discountBookingsCount: 0,
      due: 0,
      rank: 0,
      isRegular: c.isRegular,
    );
  }

  // Count only bookings belonging to this active cycle
  final Map<String, List<BookingModel>> cycleBookingsByKey = {};
  for (final b in allBookings) {
    if (b.status == BookingStatus.free || b.status == BookingStatus.winner) {
      continue;
    }
    if (baselineSet.contains(b.id)) continue;

    final bDay = DateTime(b.date.year, b.date.month, b.date.day);
    if (bDay.isBefore(startDay) || bDay.isAfter(endDay)) continue;

    final name = b.customerName.trim();
    final phone = b.customerPhone.trim();
    if (name.isEmpty && phone.isEmpty) continue;
    final k = keyFor(phone, name);
    cycleBookingsByKey.putIfAbsent(k, () => []).add(b);
  }

  for (final entry in cycleBookingsByKey.entries) {
    final k = entry.key;
    final list = entry.value;
    final first = list.first;
    final existing = baseCustomers[k];

    final totalBookings = list.length;
    final totalPaid = list.fold<double>(0, (s, b) => s + b.advance);
    final totalDiscount = list.fold<double>(0, (s, b) => s + b.discountAmount);
    final discountBookingsCount =
        list.where((b) => b.discountAmount > 0).length;
    final due = list.fold<double>(0, (s, b) => s + b.due);

    final normPhone = CustomerRepository.normalizePhone(first.customerPhone);
    final id = existing?.id ??
        (normPhone.isNotEmpty
            ? 'cust_$normPhone'
            : 'cust_${first.customerName.trim().hashCode.abs()}');

    baseCustomers[k] = CustomerModel(
      id: id,
      name: existing?.name.isNotEmpty == true
          ? existing!.name
          : first.customerName.trim(),
      phone: existing?.phone.isNotEmpty == true
          ? existing!.phone
          : first.customerPhone.trim(),
      totalBookings: totalBookings,
      totalPaid: totalPaid,
      totalDiscount: totalDiscount,
      discountBookingsCount: discountBookingsCount,
      due: due,
      rank: 0,
      isRegular: existing?.isRegular ?? (totalBookings >= 3),
    );
  }

  final sorted = baseCustomers.values.toList()
    ..sort((a, b) {
      final cmp = b.totalBookings.compareTo(a.totalBookings);
      if (cmp != 0) return cmp;
      final paidCmp = b.totalPaid.compareTo(a.totalPaid);
      if (paidCmp != 0) return paidCmp;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

  return [
    for (int i = 0; i < sorted.length; i++)
      CustomerModel(
        id: sorted[i].id,
        name: sorted[i].name,
        phone: sorted[i].phone,
        totalBookings: sorted[i].totalBookings,
        totalPaid: sorted[i].totalPaid,
        totalDiscount: sorted[i].totalDiscount,
        discountBookingsCount: sorted[i].discountBookingsCount,
        due: sorted[i].due,
        rank: i + 1,
        isRegular: sorted[i].isRegular,
      ),
  ];
});

class RewardsNotifier extends StateNotifier<
    ({List<RewardCycleModel> cycles, List<RewardRecordModel> records})> {
  final Ref _ref;
  final RewardsRepository _repo;
  StreamSubscription<
      ({List<RewardCycleModel> cycles, List<RewardRecordModel> records})>? _sub;

  RewardsNotifier(this._ref, this._repo)
      : super((cycles: _repo.getCycles(), records: _repo.getRecords())) {
    _sub = _repo.watchRewards().listen(
      (data) {
        if (mounted) {
          state = data;
          Future.microtask(() {
            _ref.read(rewardsLoadingProvider.notifier).state = false;
          });
        }
      },
      onError: (_) {
        Future.microtask(() {
          _ref.read(rewardsLoadingProvider.notifier).state = false;
        });
      },
    );
  }

  RewardCycleModel get activeCycle {
    for (final c in state.cycles) {
      if (c.isActive) return c;
    }
    return state.cycles.isNotEmpty
        ? state.cycles.first
        : RewardsRepository.defaultCycle();
  }

  Future<void> saveRewardRecord(RewardRecordModel record) async {
    await _repo.saveRewardRecord(record);
    if (!FirebaseService.isConfigured && mounted) {
      state = (cycles: _repo.getCycles(), records: _repo.getRecords());
    }
  }

  Future<void> deleteRewardRecord(String id) async {
    await _repo.deleteRewardRecord(id);
    if (!FirebaseService.isConfigured && mounted) {
      state = (cycles: _repo.getCycles(), records: _repo.getRecords());
    }
  }

  Future<void> closeCycleAndStartNext({
    required RewardCycleModel currentCycle,
    String? reason,
    String? winnerName,
    List<String> baselineBookingIds = const [],
  }) async {
    await _repo.closeCycleAndStartNext(
      currentCycle: currentCycle,
      reason: reason,
      winnerName: winnerName,
      baselineBookingIds: baselineBookingIds,
    );
    if (!FirebaseService.isConfigured && mounted) {
      state = (cycles: _repo.getCycles(), records: _repo.getRecords());
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
