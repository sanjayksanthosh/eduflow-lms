import '../core/api_client.dart';
import '../models/models.dart';
import '../repos/student_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the profile screen. Owns the student report fetch and the
/// sign-out busy flag; account actions that mutate the session live on
/// [AuthViewModel].
class ProfileViewModel extends BaseViewModel {
  ProfileViewModel({required this.studentRepo});

  /// Null for admin / mentor accounts, which have no student report.
  final StudentRepository? studentRepo;

  StudentDashboard? report;
  bool signingOut = false;

  Future<void> loadReport() async {
    final repo = studentRepo;
    if (repo == null) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      report = await repo.dashboard();
      error = null;
    } on ApiException catch (exception) {
      error = exception.message;
    } on Object {
      fail('Could not load your report. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void setSigningOut(bool value) {
    signingOut = value;
    notifyListeners();
  }
}
