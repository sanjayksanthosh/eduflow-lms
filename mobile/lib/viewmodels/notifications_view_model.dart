import '../repos/notifications_repository.dart';
import 'base_view_model.dart';

import '../models/models.dart';

/// ViewModel for the shared notifications surface (sheet + home previews).
class NotificationsViewModel extends BaseViewModel {
  NotificationsViewModel(this.repo);

  final NotificationsRepository repo;

  List<Notice> notices = <Notice>[];
  Set<String> markingIds = <String>{};
  bool markingAll = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      notices = await repo.notifications();
      error = null;
    } on Object {
      fail('Could not load your notifications. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();

  Future<void> markRead(String id) async {
    if (markingIds.contains(id)) return;
    markingIds = {...markingIds, id};
    try {
      await repo.markNotificationRead(id);
      notices = notices
          .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
          .toList();
      error = null;
    } catch (_) {
      fail('Could not mark this notification as read. Please try again.');
    } finally {
      markingIds = {...markingIds}..remove(id);
      notifyListeners();
    }
  }

  Future<void> markAllRead() async {
    if (markingAll) return;
    markingAll = true;
    try {
      await repo.markAllNotificationsRead();
      notices = notices.map((n) => n.copyWith(isRead: true)).toList();
      error = null;
    } catch (_) {
      fail('Could not mark notifications as read. Please try again.');
    } finally {
      markingAll = false;
      notifyListeners();
    }
  }
}
