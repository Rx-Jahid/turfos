import '../../../../core/services/firebase_service.dart';
import '../models/notification_model.dart';

class NotificationsRepository {
  final List<NotificationItemModel> _notifications = [];

  List<NotificationItemModel> getAllNotifications() {
    final sorted = List<NotificationItemModel>.from(_notifications)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  Stream<List<NotificationItemModel>> watchAllNotifications() {
    if (!FirebaseService.isConfigured) {
      return Stream.value(getAllNotifications());
    }
    return FirebaseService.firestore
        .collection(FirebaseService.notificationsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      _notifications
        ..clear()
        ..addAll(snap.docs
            .map((d) => NotificationItemModel.fromMap(d.data(), d.id)));
      return getAllNotifications();
    });
  }

  void addNotification(NotificationItemModel item) {
    _notifications.removeWhere((n) => n.id == item.id);
    _notifications.insert(0, item);
    if (FirebaseService.isConfigured) {
      FirebaseService.firestore
          .collection(FirebaseService.notificationsCollection)
          .doc(item.id)
          .set(item.toMap())
          .catchError((_) {});
    }
  }

  void markAsSeen(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1) return;
    _notifications[index] = _notifications[index].copyWith(isSeen: true);
    if (FirebaseService.isConfigured) {
      FirebaseService.firestore
          .collection(FirebaseService.notificationsCollection)
          .doc(id)
          .update({'isSeen': true}).catchError((_) {});
    }
  }

  void markActionTaken(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1) return;
    _notifications[index] = _notifications[index].copyWith(isActionTaken: true);
    if (FirebaseService.isConfigured) {
      FirebaseService.firestore
          .collection(FirebaseService.notificationsCollection)
          .doc(id)
          .update({'isActionTaken': true}).catchError((_) {});
    }
  }

  /// Deletes a notification only if it has been marked as seen or action taken.
  /// Returns `true` if deleted, `false` otherwise.
  bool deleteNotification(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1) return false;
    final item = _notifications[index];
    if (!item.canDelete) return false;

    _notifications.removeAt(index);
    if (FirebaseService.isConfigured) {
      FirebaseService.firestore
          .collection(FirebaseService.notificationsCollection)
          .doc(id)
          .delete()
          .catchError((_) {});
    }
    return true;
  }

  /// Deletes all notifications that are eligible for deletion (seen or action taken).
  int deleteAllDeletable() {
    final deletableIds = _notifications
        .where((n) => n.canDelete)
        .map((n) => n.id)
        .toList();
    if (deletableIds.isEmpty) return 0;

    _notifications.removeWhere((n) => n.canDelete);
    if (FirebaseService.isConfigured) {
      final batch = FirebaseService.firestore.batch();
      for (final id in deletableIds) {
        final docRef = FirebaseService.firestore
            .collection(FirebaseService.notificationsCollection)
            .doc(id);
        batch.delete(docRef);
      }
      batch.commit().catchError((_) {});
    }
    return deletableIds.length;
  }
}
