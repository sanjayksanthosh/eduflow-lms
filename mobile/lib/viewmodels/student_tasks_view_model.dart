import '../models/models.dart';
import '../repos/student_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the student tasks screen: assignments + notices with
/// client-side pagination and reload after a submission.
class StudentTasksViewModel extends BaseViewModel {
  StudentTasksViewModel(this.repo);

  final StudentRepository repo;

  List<Assignment> assignments = const [];
  List<Notice> notices = const [];
  int visibleAssignments = 5;
  int visibleNotices = 5;

  static const pageSize = 5;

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
      notices = (results[1] as List).cast<Notice>().toList();
      visibleAssignments = pageSize;
      visibleNotices = pageSize;
      error = null;
    } on Object {
      fail('Could not load your tasks. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();

  void loadMoreAssignments() {
    visibleAssignments = visibleAssignments >= assignments.length
        ? assignments.length
        : visibleAssignments + pageSize;
    notifyListeners();
  }

  void loadMoreNotices() {
    visibleNotices = visibleNotices >= notices.length
        ? notices.length
        : visibleNotices + pageSize;
    notifyListeners();
  }

  Future<void> resetPagination() async {
    visibleAssignments = pageSize;
    visibleNotices = pageSize;
    notifyListeners();
  }
}
