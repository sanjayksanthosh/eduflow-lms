import '../models/models.dart';
import 'base_view_model.dart';

/// ViewModel for the shared batch detail page.
class BatchDetailViewModel extends BaseViewModel {
  BatchDetailViewModel({
    required this.loadDetail,
    this.onDelete,
  });

  final Future<BatchDetail> Function() loadDetail;
  final Future<void> Function()? onDelete;

  BatchDetail? detail;
  bool showAllStudents = false;
  bool deleting = false;

  List<StudentRow> get students => detail?.students ?? const <StudentRow>[];

  List<StudentRow> get visible =>
      showAllStudents ? students : students.take(4).toList(growable: false);

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      detail = await loadDetail();
      error = null;
    } on Object {
      fail('Could not open this batch. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();

  void toggleStudents() {
    showAllStudents = !showAllStudents;
    notifyListeners();
  }

  Future<bool> delete() async {
    final action = onDelete;
    if (action == null || deleting) return false;
    deleting = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on Object catch (exception) {
      error = '$exception';
      return false;
    } finally {
      deleting = false;
      notifyListeners();
    }
  }
}
