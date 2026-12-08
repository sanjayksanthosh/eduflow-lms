import '../core/api_client.dart';
import '../models/models.dart';
import '../repos/admin_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the admin students list: search, paging and the batch list
/// used by the add-student form.
class AdminStudentsViewModel extends BaseViewModel {
  AdminStudentsViewModel(this.repo);

  final AdminRepository repo;

  String search = '';
  int page = 1;
  List<StudentRow> students = const <StudentRow>[];
  List<BatchRow> batches = const <BatchRow>[];

  Future<void> load({int page = 1}) async {
    this.page = page;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await repo.students(search: search.trim(), page: page);
      students = result.items;
      error = null;
    } on ApiException catch (exception) {
      error = exception.message;
    } on Object {
      fail('Could not load students. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
    await _loadBatches();
  }

  Future<void> _loadBatches() async {
    try {
      batches = await repo.batches();
      notifyListeners();
    } on Object {
      // Batches are optional for the add form.
    }
  }

  void setSearch(String value) {
    search = value;
  }

  Future<void> reload() => load(page: page);
}

/// ViewModel for the student detail dialog. Owns the loaded [StudentDetail]
/// plus the mutation actions (status, batch, password, edits).
class AdminStudentDetailViewModel extends BaseViewModel {
  AdminStudentDetailViewModel({
    required this.repo,
    required this.studentId,
  });

  final AdminRepository repo;
  final String studentId;

  StudentDetail? student;
  String? busyLabel;

  bool get busy => busyLabel != null;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      student = await repo.student(studentId);
      error = null;
    } on ApiException catch (exception) {
      error = exception.message;
    } on Object {
      fail('Could not load this student. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();

  Future<bool> setStatus(String status) =>
      run(() => repo.setStatus(studentId, status), 'status');

  Future<bool> assignBatch(String batchId) =>
      run(() => repo.assignBatch(studentId, batchId), 'batch');

  Future<bool> resetPassword(String password) =>
      run(() => repo.resetPassword(studentId, password), 'password');

  Future<bool> updateStudent(Map<String, dynamic> payload) =>
      run(() => repo.updateStudent(studentId, payload), 'edit');

  /// Runs a mutation while exposing [busyLabel] to the view.
  Future<bool> run(Future<void> Function() action, String label) async {
    if (busyLabel != null) return false;
    busyLabel = label;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on ApiException catch (exception) {
      error = exception.message;
      return false;
    } on Object {
      fail('Something went wrong. Please try again.');
      return false;
    } finally {
      busyLabel = null;
      notifyListeners();
    }
  }
}

/// ViewModel for the add / edit student form dialogs.
class StudentFormViewModel extends BaseViewModel {
  StudentFormViewModel(this.repo);

  final AdminRepository repo;

  bool saving = false;

  Future<bool> create(Map<String, dynamic> payload) =>
      _save(() => repo.createStudent(payload));

  Future<bool> update(String id, Map<String, dynamic> payload) =>
      _save(() => repo.updateStudent(id, payload));

  Future<bool> _save(Future<void> Function() action) async {
    if (saving) return false;
    saving = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on ApiException catch (exception) {
      error = exception.message;
      return false;
    } on Object {
      fail('Could not save the student. Please try again.');
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
