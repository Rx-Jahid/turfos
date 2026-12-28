import '../../../../core/services/firebase_service.dart';
import '../models/reward_models.dart';

class RewardsRepository {
  final List<RewardCycleModel> _cycles = [];
  final List<RewardRecordModel> _records = [];

  static RewardCycleModel defaultCycle() {
    final now = DateTime.now();
    return RewardCycleModel(
      id: 'cycle_1',
      cycleNumber: 1,
      startDate: DateTime(now.year, 1, 1),
      endDate: DateTime(now.year, 12, 31),
      isActive: true,
    );
  }

  List<RewardCycleModel> getCycles() {
    if (_cycles.isEmpty) return [defaultCycle()];
    final sorted = List<RewardCycleModel>.from(_cycles)
      ..sort((a, b) => b.cycleNumber.compareTo(a.cycleNumber));
    return List.unmodifiable(sorted);
  }

  List<RewardRecordModel> getRecords() {
    final sorted = List<RewardRecordModel>.from(_records)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  Stream<({List<RewardCycleModel> cycles, List<RewardRecordModel> records})>
      watchRewards() {
    if (!FirebaseService.isConfigured) {
      return Stream.value((cycles: getCycles(), records: getRecords()));
    }
    return FirebaseService.firestore
        .collection(FirebaseService.rewardsCollection)
        .snapshots()
        .map((snap) {
      _cycles.clear();
      _records.clear();
      for (final doc in snap.docs) {
        final data = doc.data();
        final docType = data['docType'] as String?;
        if (docType == 'cycle' || doc.id.startsWith('cycle_')) {
          _cycles.add(RewardCycleModel.fromMap(data, doc.id));
        } else {
          _records.add(RewardRecordModel.fromMap(data, doc.id));
        }
      }
      return (cycles: getCycles(), records: getRecords());
    });
  }

  Future<void> saveRewardRecord(RewardRecordModel record) async {
    _records.removeWhere((r) => r.id == record.id);
    _records.insert(0, record);
    if (FirebaseService.isConfigured) {
      await FirebaseService.firestore
          .collection(FirebaseService.rewardsCollection)
          .doc(record.id)
          .set(record.toMap());
    }
  }

  Future<void> deleteRewardRecord(String id) async {
    _records.removeWhere((r) => r.id == id);
    if (FirebaseService.isConfigured) {
      await FirebaseService.firestore
          .collection(FirebaseService.rewardsCollection)
          .doc(id)
          .delete();
    }
  }

  Future<void> closeCycleAndStartNext({
    required RewardCycleModel currentCycle,
    required String? reason,
    required String? winnerName,
    List<String> baselineBookingIds = const [],
  }) async {
    final now = DateTime.now();
    final closed = RewardCycleModel(
      id: currentCycle.id,
      cycleNumber: currentCycle.cycleNumber,
      startDate: currentCycle.startDate,
      endDate: currentCycle.endDate,
      isActive: false,
      closedReason: reason?.trim().isNotEmpty == true ? reason!.trim() : null,
      winnerName: winnerName,
      closedAt: now,
      baselineBookingIds: currentCycle.baselineBookingIds,
    );

    final nextNum = currentCycle.cycleNumber + 1;
    final nextStart = DateTime(now.year, now.month, now.day);
    final nextEnd = DateTime(now.year + 1, 12, 31);
    final nextCycle = RewardCycleModel(
      id: 'cycle_$nextNum',
      cycleNumber: nextNum,
      startDate: nextStart,
      endDate: nextEnd,
      isActive: true,
      baselineBookingIds: baselineBookingIds,
    );

    _cycles
      ..removeWhere((c) => c.id == closed.id || c.id == nextCycle.id)
      ..add(closed)
      ..add(nextCycle);

    if (FirebaseService.isConfigured) {
      final batch = FirebaseService.firestore.batch();
      final col = FirebaseService.firestore
          .collection(FirebaseService.rewardsCollection);
      batch.set(col.doc(closed.id), closed.toMap());
      batch.set(col.doc(nextCycle.id), nextCycle.toMap());
      await batch.commit();
    }
  }
}
