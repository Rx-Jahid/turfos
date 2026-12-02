import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/firebase_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/notifications_repository.dart';

final notificationsRepositoryProvider =
    Provider<NotificationsRepository>((ref) {
  return NotificationsRepository();
});

final notificationsLoadingProvider = StateProvider<bool>((ref) {
  return FirebaseService.isConfigured;
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);
  return notifications.where((n) => !n.isSeen && !n.isActionTaken).length;
});

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<NotificationItemModel>>(
        (ref) {
  final repo = ref.watch(notificationsRepositoryProvider);
  return NotificationsNotifier(ref, repo);
});

class NotificationsNotifier
    extends StateNotifier<List<NotificationItemModel>> {
  final Ref _ref;
  final NotificationsRepository _repo;
  StreamSubscription<List<NotificationItemModel>>? _sub;
  final Set<String> _knownIds = {};
  bool _initialLoaded = false;

  NotificationsNotifier(this._ref, this._repo)
      : super(_repo.getAllNotifications()) {
    _sub = _repo.watchAllNotifications().listen(
      (items) {
        if (!mounted) return;
        if (_initialLoaded) {
          final currentUserId =
              _ref.read(currentUserProvider).userId.trim().toLowerCase();
          for (final item in items) {
            if (!_knownIds.contains(item.id)) {
              final creator = item.createdByUserId.trim().toLowerCase();
              if (!item.isSeen &&
                  (creator.isEmpty || creator != currentUserId)) {
                NotificationService.showInstantNotification(
                  title: item.title,
                  body: item.body,
                );
              }
            }
          }
        }
        _knownIds
          ..clear()
          ..addAll(items.map((e) => e.id));
        _initialLoaded = true;

        state = items;
        Future.microtask(() {
          _ref.read(notificationsLoadingProvider.notifier).state = false;
        });
      },
      onError: (_) {
        Future.microtask(() {
          _ref.read(notificationsLoadingProvider.notifier).state = false;
        });
      },
    );
  }

  void addNotification(NotificationItemModel item) {
    _knownIds.add(item.id);
    _repo.addNotification(item);
    state = _repo.getAllNotifications();
  }

  void markAsSeen(String id) {
    _repo.markAsSeen(id);
    state = _repo.getAllNotifications();
  }

  void markActionTaken(String id) {
    _repo.markActionTaken(id);
    state = _repo.getAllNotifications();
  }

  bool deleteNotification(String id) {
    final deleted = _repo.deleteNotification(id);
    if (deleted) {
      state = _repo.getAllNotifications();
    }
    return deleted;
  }

  int deleteAllDeletable() {
    final count = _repo.deleteAllDeletable();
    if (count > 0) {
      state = _repo.getAllNotifications();
    }
    return count;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
