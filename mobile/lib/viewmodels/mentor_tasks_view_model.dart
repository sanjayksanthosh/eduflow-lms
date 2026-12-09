import '../core/api_client.dart';
import '../models/models.dart';
import '../repos/mentor_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the mentor tasks screen: assignments + announcements with a
/// refresh token so the shell can force a reload after publishing.
class MentorTasksViewModel extends BaseViewModel {
  MentorTasksViewModel(this.repo);

  final MentorRepository repo;

  List<Assignment> assignments = <Assignment>[];
  List<Notice> announcements = <Notice>[];

  bool creatingAnnouncement = false;
  String? announcementError;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait<Object>([
        repo.assignments(),
        repo.announcements(),
      ]);
      assignments = (results[0] as List).cast<Assignment>().toList();
      announcements = (results[1] as List).cast<Notice>().toList();
      error = null;
    } on Object {
      fail('Could not load your tasks. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();

  Future<bool> createAnnouncement(String title, String content) async {
    if (creatingAnnouncement) return false;
    creatingAnnouncement = true;
    announcementError = null;
    notifyListeners();
    try {
      await repo.createAnnouncement(title, content, 'ALL');
      await load();
      return true;
    } on ApiException catch (exception) {
      announcementError = exception.message;
      return false;
    } on Object {
      announcementError = 'Could not publish the announcement.';
      return false;
    } finally {
      creatingAnnouncement = false;
      notifyListeners();
    }
  }
}
