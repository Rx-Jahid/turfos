import 'package:cloud_firestore/cloud_firestore.dart';

class RewardCycleModel {
  final String id;
  final int cycleNumber;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final String? closedReason;
  final String? winnerName;
  final DateTime? closedAt;
  final List<String> baselineBookingIds;

  const RewardCycleModel({
    required this.id,
    required this.cycleNumber,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    this.closedReason,
    this.winnerName,
    this.closedAt,
    this.baselineBookingIds = const [],
  });

  int get daysRemaining {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    final diff = end.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  Map<String, dynamic> toMap() {
    return {
      'docType': 'cycle',
      'cycleNumber': cycleNumber,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'isActive': isActive,
      'closedReason': closedReason,
      'winnerName': winnerName,
      'closedAt': closedAt != null ? Timestamp.fromDate(closedAt!) : null,
      'baselineBookingIds': baselineBookingIds,
    };
  }

  factory RewardCycleModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic v, DateTime fallback) {
      if (v is Timestamp) return v.toDate();
      if (v is String) return DateTime.tryParse(v) ?? fallback;
      return fallback;
    }

    final now = DateTime.now();
    return RewardCycleModel(
      id: docId,
      cycleNumber: (map['cycleNumber'] as num?)?.toInt() ?? 1,
      startDate: parseDate(map['startDate'], DateTime(now.year, 1, 1)),
      endDate: parseDate(map['endDate'], DateTime(now.year, 12, 31)),
      isActive: map['isActive'] as bool? ?? true,
      closedReason: map['closedReason'] as String?,
      winnerName: map['winnerName'] as String?,
      closedAt:
          map['closedAt'] != null ? parseDate(map['closedAt'], now) : null,
      baselineBookingIds: (map['baselineBookingIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}

class RewardRecordModel {
  final String id;
  final int cycleNumber;
  final String customerName;
  final String customerPhone;
  final int rank;
  final int bookingsCount;
  final String type; // 'free_slot' | 'gift'
  final String description;
  final DateTime date;
  final String note;
  final String? bookingId;
  final DateTime createdAt;

  const RewardRecordModel({
    required this.id,
    required this.cycleNumber,
    required this.customerName,
    this.customerPhone = '',
    required this.rank,
    required this.bookingsCount,
    required this.type,
    required this.description,
    required this.date,
    this.note = '',
    this.bookingId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'docType': 'reward',
      'cycleNumber': cycleNumber,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'rank': rank,
      'bookingsCount': bookingsCount,
      'type': type,
      'description': description,
      'date': Timestamp.fromDate(date),
      'note': note,
      'bookingId': bookingId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory RewardRecordModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic v, DateTime fallback) {
      if (v is Timestamp) return v.toDate();
      if (v is String) return DateTime.tryParse(v) ?? fallback;
      return fallback;
    }

    final now = DateTime.now();
    return RewardRecordModel(
      id: docId,
      cycleNumber: (map['cycleNumber'] as num?)?.toInt() ?? 1,
      customerName: map['customerName'] as String? ?? '',
      customerPhone: map['customerPhone'] as String? ?? '',
      rank: (map['rank'] as num?)?.toInt() ?? 1,
      bookingsCount: (map['bookingsCount'] as num?)?.toInt() ?? 0,
      type: map['type'] as String? ?? 'gift',
      description: map['description'] as String? ?? '',
      date: parseDate(map['date'], now),
      note: map['note'] as String? ?? '',
      bookingId: map['bookingId'] as String?,
      createdAt: parseDate(map['createdAt'], now),
    );
  }
}
