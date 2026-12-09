import '../models/models.dart';
import '../repos/admin_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the admin home dashboard.
class AdminHomeViewModel extends BaseViewModel {
  AdminHomeViewModel(this.repo);

  final AdminRepository repo;

  AdminDashboard? dashboard;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      dashboard = await repo.dashboard();
      error = null;
    } on Object {
      fail('Could not load the admin dashboard. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();
}
