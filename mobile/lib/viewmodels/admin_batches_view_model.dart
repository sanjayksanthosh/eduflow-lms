import '../core/api_client.dart';
import '../models/models.dart';
import '../repos/admin_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the admin batches / mentors / courses screen.
class AdminBatchesViewModel extends BaseViewModel {
  AdminBatchesViewModel(this.repo);

  final AdminRepository repo;

  List<BatchRow> batches = const <BatchRow>[];
  List<MentorRow> mentors = const <MentorRow>[];
  List<CourseProgress> courses = const <CourseProgress>[];

  bool batchesLoading = false;
  bool mentorsLoading = false;
  bool coursesLoading = false;

  String? batchesError;
  String? mentorsError;
  String? coursesError;

  Future<void> load() async {
    await Future.wait<void>([loadBatches(), loadMentors(), loadCourses()]);
  }

  Future<void> reload() => load();

  Future<BatchDetail> batchDetail(String id) => repo.batchDetail(id);

  Future<void> deleteBatch(String id) => repo.deleteBatch(id);

  Future<void> removeStudent(String batchId, String studentId) =>
      repo.removeStudentFromBatch(batchId, studentId);

  Future<void> loadBatches() async {
    batchesLoading = true;
    batchesError = null;
    notifyListeners();
    try {
      batches = await repo.batches();
      batchesError = null;
    } on ApiException catch (exception) {
      batchesError = exception.message;
    } on Object {
      batchesError = 'Could not load batches. Please try again.';
    } finally {
      batchesLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMentors() async {
    mentorsLoading = true;
    mentorsError = null;
    notifyListeners();
    try {
      mentors = await repo.mentors();
      mentorsError = null;
    } on ApiException catch (exception) {
      mentorsError = exception.message;
    } on Object {
      mentorsError = 'Could not load mentors. Please try again.';
    } finally {
      mentorsLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCourses() async {
    coursesLoading = true;
    coursesError = null;
    notifyListeners();
    try {
      courses = await repo.courses();
      coursesError = null;
    } on ApiException catch (exception) {
      coursesError = exception.message;
    } on Object {
      coursesError = 'Could not load courses. Please try again.';
    } finally {
      coursesLoading = false;
      notifyListeners();
    }
  }
}

/// ViewModel for the create / edit batch dialog.
class BatchFormViewModel extends BaseViewModel {
  BatchFormViewModel({required this.repo, this.batchId});

  final AdminRepository repo;
  final String? batchId;

  bool saving = false;

  Future<bool> save(Map<String, dynamic> payload) async {
    if (saving) return false;
    saving = true;
    error = null;
    notifyListeners();
    try {
      if (batchId == null) {
        await repo.createBatch(payload);
      } else {
        await repo.updateBatch(batchId!, payload);
      }
      return true;
    } on ApiException catch (exception) {
      error = exception.message;
      return false;
    } on Object catch (exception) {
      error = '$exception';
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}

/// ViewModel for the "assign students to batch" dialog.
class AssignStudentsViewModel extends BaseViewModel {
  AssignStudentsViewModel({
    required this.repo,
    required this.batchId,
    required this.existingIds,
  });

  final AdminRepository repo;
  final String batchId;
  final Set<String> existingIds;

  List<StudentRow> students = const <StudentRow>[];
  final Set<String> selected = <String>{};
  String query = '';
  bool saving = false;

  bool get canSave => selected.isNotEmpty && !saving;

  List<StudentRow> get visibleStudents {
    final needle = query.trim().toLowerCase();
    return students.where((student) {
      if (existingIds.contains(student.id)) return false;
      if (needle.isEmpty) return true;
      return student.name.toLowerCase().contains(needle) ||
          student.email.toLowerCase().contains(needle) ||
          student.admissionNumber.toLowerCase().contains(needle);
    }).toList(growable: false);
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await repo.allStudents();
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
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void toggle(String id, bool checked) {
    if (checked) {
      selected.add(id);
    } else {
      selected.remove(id);
    }
    notifyListeners();
  }

  Future<bool> save() async {
    if (selected.isEmpty || saving) return false;
    saving = true;
    error = null;
    notifyListeners();
    try {
      await repo.assignStudents(batchId, selected.toList());
      return true;
    } on ApiException catch (exception) {
      error = exception.message;
      return false;
    } on Object catch (exception) {
      error = '$exception';
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}

/// ViewModel for the create / edit mentor dialog.
class MentorFormViewModel extends BaseViewModel {
  MentorFormViewModel({required this.repo, this.mentorId});

  final AdminRepository repo;
  final String? mentorId;

  bool saving = false;

  Future<bool> create(Map<String, dynamic> payload) async {
    if (mentorId != null) return false;
    return _run(() => repo.createMentor(payload));
  }

  Future<bool> update(
    Map<String, dynamic> payload, {
    String? newPassword,
  }) async {
    final id = mentorId;
    if (id == null) return false;
    return _run(() async {
      await repo.updateMentor(id, payload);
      if (newPassword != null && newPassword.isNotEmpty) {
        await repo.resetMentorPassword(id, newPassword);
      }
    });
  }

  Future<bool> _run(Future<void> Function() action) async {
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
    } on Object catch (exception) {
      error = '$exception';
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}

/// ViewModel for the create / edit course dialog.
class CourseFormViewModel extends BaseViewModel {
  CourseFormViewModel({required this.repo, this.courseId});

  final AdminRepository repo;
  final String? courseId;

  bool saving = false;

  Future<bool> save(Map<String, dynamic> payload) async {
    if (saving) return false;
    saving = true;
    error = null;
    notifyListeners();
    try {
      if (courseId == null) {
        await repo.createCourse(payload);
      } else {
        await repo.updateCourse(courseId!, payload);
      }
      return true;
    } on ApiException catch (exception) {
      error = exception.message;
      return false;
    } on Object catch (exception) {
      error = '$exception';
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  Future<bool> delete() async {
    final id = courseId;
    if (id == null || saving) return false;
    saving = true;
    error = null;
    notifyListeners();
    try {
      await repo.deleteCourse(id);
      return true;
    } on ApiException catch (exception) {
      error = exception.message;
      return false;
    } on Object catch (exception) {
      error = '$exception';
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
