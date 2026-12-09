import '../models/models.dart';
import '../repos/student_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the student attendance screen: history + summary.
class StudentAttendanceViewModel extends BaseViewModel {
  StudentAttendanceViewModel(this.repo);

  final StudentRepository repo;

  static const pageSize = 6;

  AttendanceHistory? history;
  int visible = pageSize;

  List<AttendanceRecord> get records {
    final all = history?.records ?? const <AttendanceRecord>[];
    return all.take(visible).toList();
  }

  bool get canExpand =>
      (history?.records.length ?? 0) > pageSize;

  bool get showingAll =>
      visible >= (history?.records.length ?? 0);

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      history = await repo.attendance();
      visible = pageSize;
      error = null;
    } on Object {
      fail('Could not load your attendance. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();

  void toggleVisible() {
    final total = history?.records.length ?? 0;
    visible = visible >= total ? pageSize : (visible + pageSize).clamp(pageSize, total);
    notifyListeners();
  }
}
