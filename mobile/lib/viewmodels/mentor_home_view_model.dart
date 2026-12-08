import '../models/models.dart';
import '../repos/mentor_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the mentor home screen: dashboard summary with stats,
/// today's classes, upcoming assignments and announcements.
class MentorHomeViewModel extends BaseViewModel {
  MentorHomeViewModel(this.repo);

  final MentorRepository repo;

  MentorDashboard? dashboard;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      dashboard = await repo.dashboard();
      error = null;
    } on Object {
      fail('Could not load your mentor dashboard. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();
}
