class NotificationItemModel {
  final String id;
  final String title;
  final String body;
  final String time;
  final String actionLabel;
  final String category; // 'calls', 'payments', 'other'
  final bool isDone;

  const NotificationItemModel({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.actionLabel,
    required this.category,
    this.isDone = false,
  });
}
