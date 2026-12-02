import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationItemModel {
  final String id;
  final String title;
  final String body;
  final String time;
  final String actionLabel;
  final String category; // 'calls', 'payments', 'other'
  final bool isSeen;
  final bool isActionTaken;
  final DateTime createdAt;
  final String createdByUserId;
  final String createdByName;

  const NotificationItemModel({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.actionLabel,
    required this.category,
    this.isSeen = false,
    this.isActionTaken = false,
    required this.createdAt,
    this.createdByUserId = '',
    this.createdByName = '',
  });

  /// Only notifications that have been marked as seen OR have had action taken
  /// can be deleted.
  bool get canDelete => isSeen || isActionTaken;

  NotificationItemModel copyWith({
    String? id,
    String? title,
    String? body,
    String? time,
    String? actionLabel,
    String? category,
    bool? isSeen,
    bool? isActionTaken,
    DateTime? createdAt,
    String? createdByUserId,
    String? createdByName,
  }) {
    return NotificationItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      time: time ?? this.time,
      actionLabel: actionLabel ?? this.actionLabel,
      category: category ?? this.category,
      isSeen: isSeen ?? this.isSeen,
      isActionTaken: isActionTaken ?? this.isActionTaken,
      createdAt: createdAt ?? this.createdAt,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      createdByName: createdByName ?? this.createdByName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': body,
      'time': time,
      'actionLabel': actionLabel,
      'category': category,
      'isSeen': isSeen,
      'isActionTaken': isActionTaken,
      'createdAt': Timestamp.fromDate(createdAt),
      'createdByUserId': createdByUserId,
      'createdByName': createdByName,
    };
  }

  factory NotificationItemModel.fromMap(Map<String, dynamic> map, String id) {
    final rawCreatedAt = map['createdAt'];
    DateTime parsedCreatedAt = DateTime.now();
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is String) {
      parsedCreatedAt = DateTime.tryParse(rawCreatedAt) ?? DateTime.now();
    }

    return NotificationItemModel(
      id: id,
      title: (map['title'] as String?) ?? '',
      body: (map['body'] as String?) ?? '',
      time: (map['time'] as String?) ?? '',
      actionLabel: (map['actionLabel'] as String?) ?? 'সম্পন্ন করুন',
      category: (map['category'] as String?) ?? 'other',
      isSeen: (map['isSeen'] as bool?) ?? false,
      isActionTaken: (map['isActionTaken'] as bool?) ??
          (map['isDone'] as bool?) ??
          false,
      createdAt: parsedCreatedAt,
      createdByUserId: (map['createdByUserId'] as String?) ?? '',
      createdByName: (map['createdByName'] as String?) ?? '',
    );
  }
}
