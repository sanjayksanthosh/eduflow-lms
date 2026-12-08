import '../models/models.dart';
import '../repos/student_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the student home screen: dashboard summary, notifications
/// preview and featured courses, plus interest / read-marking actions.
class StudentHomeViewModel extends BaseViewModel {
  StudentHomeViewModel(this.repo);

  final StudentRepository repo;

  StudentDashboard? dashboard;
  List<Notice> notifications = const [];
  List<Course> featuredCourses = const [];
  final Set<String> interestedCourses = <String>{};
  Set<String> markingNotificationIds = <String>{};
  bool markingAllNotifications = false;
  Future<void> loadInitial() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait<Object>([
        repo.dashboard(),
        repo.notifications(),
        repo.exploreCourses(),
      ]);
      dashboard = results[0] as StudentDashboard;
      notifications = (results[1] as List).cast<Notice>().toList();
      featuredCourses = (results[2] as List).cast<Course>().toList();
      error = null;
    } on Object {
      fail('Could not load your home feed. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadInitial();
  }

  Future<void> markAllRead() async {
    if (markingAllNotifications) return;
    markingAllNotifications = true;
    try {
      await repo.markAllNotificationsRead();
      notifications = await repo.notifications();
    } on Object {
      fail('Could not mark notifications as read. Please try again.');
    } finally {
      markingAllNotifications = false;
      notifyListeners();
    }
  }

  Future<void> markRead(Notice notice) async {
    if (markingNotificationIds.contains(notice.id)) return;
    markingNotificationIds = {...markingNotificationIds, notice.id};
    try {
      await repo.markNotificationRead(notice.id);
      notifications = notifications
          .map((n) => n.id == notice.id ? n.copyWith(isRead: true) : n)
          .toList();
      error = null;
    } on Object {
      fail('Could not mark this notification as read. Please try again.');
    } finally {
      markingNotificationIds = {...markingNotificationIds}..remove(notice.id);
      notifyListeners();
    }
  }

  Future<String?> expressInterest(Course course) async {
    try {
      final result = await repo.expressCourseInterest(course.id);
      interestedCourses.add(course.id);
      return result.message;
    } on Object {
      fail('Could not send interest. Please try again.');
      return null;
    }
  }
}
