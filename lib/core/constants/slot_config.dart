import '../enums/slot_period.dart';

class SlotDefinition {
  final int index;
  final String startTime;
  final String endTime;
  final double defaultPrice;
  final SlotPeriod period;

  const SlotDefinition({
    required this.index,
    required this.startTime,
    required this.endTime,
    required this.defaultPrice,
    required this.period,
  });

  String get timeRange => '$startTime – $endTime';

  SlotDefinition copyWith({
    int? index,
    String? startTime,
    String? endTime,
    double? defaultPrice,
    SlotPeriod? period,
  }) {
    return SlotDefinition(
      index: index ?? this.index,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      defaultPrice: defaultPrice ?? this.defaultPrice,
      period: period ?? this.period,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'index': index,
      'startTime': startTime,
      'endTime': endTime,
      'defaultPrice': defaultPrice,
      'period': period.name,
    };
  }

  factory SlotDefinition.fromMap(Map<String, dynamic> map) {
    final periodName = (map['period'] as String? ?? '').trim().toLowerCase();
    return SlotDefinition(
      index: (map['index'] as num?)?.toInt() ?? 0,
      startTime: map['startTime'] as String? ?? '',
      endTime: map['endTime'] as String? ?? '',
      defaultPrice: (map['defaultPrice'] as num?)?.toDouble() ?? 0,
      period: SlotPeriod.values.firstWhere(
        (e) => e.name == periodName,
        orElse: () => SlotPeriod.morning,
      ),
    );
  }
}

class SlotConfig {
  SlotConfig._();

  static const List<SlotDefinition> defaultSlots = [
    // সকাল
    SlotDefinition(index: 0, startTime: '06:00 AM', endTime: '07:30 AM', defaultPrice: 2500, period: SlotPeriod.morning),
    SlotDefinition(index: 1, startTime: '07:30 AM', endTime: '09:00 AM', defaultPrice: 2500, period: SlotPeriod.morning),
    SlotDefinition(index: 2, startTime: '09:00 AM', endTime: '10:30 AM', defaultPrice: 2300, period: SlotPeriod.morning),
    SlotDefinition(index: 3, startTime: '10:30 AM', endTime: '12:00 PM', defaultPrice: 2200, period: SlotPeriod.morning),
    // দুপুর
    SlotDefinition(index: 4, startTime: '12:00 PM', endTime: '01:30 PM', defaultPrice: 2200, period: SlotPeriod.midday),
    SlotDefinition(index: 5, startTime: '01:30 PM', endTime: '03:00 PM', defaultPrice: 2200, period: SlotPeriod.midday),
    SlotDefinition(index: 6, startTime: '03:00 PM', endTime: '04:30 PM', defaultPrice: 2500, period: SlotPeriod.midday),
    SlotDefinition(index: 7, startTime: '04:30 PM', endTime: '06:00 PM', defaultPrice: 2500, period: SlotPeriod.midday),
    // রাত
    SlotDefinition(index: 8, startTime: '06:00 PM', endTime: '07:30 PM', defaultPrice: 3000, period: SlotPeriod.night),
    SlotDefinition(index: 9, startTime: '07:30 PM', endTime: '09:00 PM', defaultPrice: 3000, period: SlotPeriod.night),
    SlotDefinition(index: 10, startTime: '09:00 PM', endTime: '10:30 PM', defaultPrice: 3000, period: SlotPeriod.night),
    SlotDefinition(index: 11, startTime: '10:30 PM', endTime: '12:00 AM', defaultPrice: 3000, period: SlotPeriod.night),
    SlotDefinition(index: 12, startTime: '12:00 AM', endTime: '01:30 AM', defaultPrice: 2500, period: SlotPeriod.night),
    SlotDefinition(index: 13, startTime: '01:30 AM', endTime: '03:00 AM', defaultPrice: 2500, period: SlotPeriod.night),
  ];
}
