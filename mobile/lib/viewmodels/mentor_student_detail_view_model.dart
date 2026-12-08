import '../models/models.dart';
import '../repos/mentor_repository.dart';
import 'base_view_model.dart';

/// Result of a bulk lesson update so the View can show the right feedback.
class LessonBulkResult {
  const LessonBulkResult({
    required this.total,
    required this.failed,
    required this.noTargets,
  });

  final int total;
  final int failed;
  final bool noTargets;

  bool get success => failed == 0;
}

/// ViewModel for the mentor-side learner detail. Profile, attendance and
/// lesson data is fetched lazily, only when the mentor opens that tab, and is
/// exposed as plain state (data + loading + error) for the View to render.
class MentorStudentDetailViewModel extends BaseViewModel {
  MentorStudentDetailViewModel({
    required this.repo,
    required this.student,
  });

  final MentorRepository repo;
  final MentorStudent student;

  StudentDetail? profile;
  AttendanceHistory? attendance;
  MentorStudentLessons? lessons;

  bool profileLoading = false;
  bool attendanceLoading = false;
  bool lessonsLoading = false;

  String? profileError;
  String? attendanceError;
  String? lessonsError;

  final Set<String> busyLessonIds = <String>{};

  void loadFor(int index) {
    switch (index) {
      case 1:
        if (profile == null) loadProfile();
        break;
      case 2:
        if (attendance == null) loadAttendance();
        break;
      case 3:
        loadLessons();
        break;
    }
  }

  Future<void> loadProfile() async {
    if (profileLoading) return;
    profileLoading = true;
    profileError = null;
    notifyListeners();
    try {
      profile = await repo.student(student.id);
      profileError = null;
    } on Object catch (exception) {
      profileError = '$exception';
    } finally {
      profileLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAttendance() async {
    if (attendanceLoading) return;
    attendanceLoading = true;
    attendanceError = null;
    notifyListeners();
    try {
      attendance = await repo.studentAttendance(student.id);
      attendanceError = null;
    } on Object catch (exception) {
      attendanceError = '$exception';
    } finally {
      attendanceLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadLessons() async {
    final batchId = student.batchId;
    if (batchId == null || lessonsLoading) return;
    lessonsLoading = true;
    lessonsError = null;
    notifyListeners();
    try {
      lessons = await repo.studentLessons(batchId, student.id);
      lessonsError = null;
    } on Object catch (exception) {
      lessonsError = '$exception';
    } finally {
      lessonsLoading = false;
      notifyListeners();
    }
  }

  Future<void> reloadLessons() => loadLessons();

  Future<bool> toggleLesson(MentorLesson lesson) async {
    final batchId = student.batchId;
    if (batchId == null || busyLessonIds.contains(lesson.id)) return false;
    busyLessonIds.add(lesson.id);
    notifyListeners();
    try {
      await repo.setStudentLesson(
        batchId,
        student.id,
        lesson.id,
        completed: !lesson.completed,
      );
      reloadLessons();
      return true;
    } on Object {
      return false;
    } finally {
      busyLessonIds.remove(lesson.id);
      notifyListeners();
    }
  }

  Future<LessonBulkResult> setAllLessonsCompleted(bool completed) async {
    final data = lessons;
    if (data == null) {
      return const LessonBulkResult(total: 0, failed: 1, noTargets: true);
    }
    final targets = data.lessons
        .where((lesson) => lesson.completed != completed)
        .toList(growable: false);
    if (targets.isEmpty) {
      return const LessonBulkResult(total: 0, failed: 0, noTargets: true);
    }
    return _applyLessonUpdates(targets, completed);
  }

  Future<LessonBulkResult> markUpToLesson(int index, bool completed) async {
    final data = lessons;
    if (data == null) {
      return const LessonBulkResult(total: 0, failed: 1, noTargets: true);
    }
    final list = data.lessons;
    if (index < 0 || index >= list.length) {
      return const LessonBulkResult(total: 0, failed: 0, noTargets: true);
    }
    final targets = <MentorLesson>[];
    for (var i = 0; i <= index; i++) {
      if (list[i].completed != completed) targets.add(list[i]);
    }
    if (targets.isEmpty) {
      return const LessonBulkResult(total: 0, failed: 0, noTargets: true);
    }
    return _applyLessonUpdates(targets, completed);
  }

  Future<LessonBulkResult> _applyLessonUpdates(
    List<MentorLesson> targets,
    bool completed,
  ) async {
    final batchId = student.batchId;
    if (batchId == null) {
      return LessonBulkResult(
        total: targets.length,
        failed: targets.length,
        noTargets: false,
      );
    }
    for (final lesson in targets) {
      busyLessonIds.add(lesson.id);
    }
    notifyListeners();
    var failed = 0;
    for (final lesson in targets) {
      try {
        await repo.setStudentLesson(
          batchId,
          student.id,
          lesson.id,
          completed: completed,
        );
      } on Object {
        failed++;
      } finally {
        busyLessonIds.remove(lesson.id);
        notifyListeners();
      }
    }
    reloadLessons();
    return LessonBulkResult(
      total: targets.length,
      failed: failed,
      noTargets: false,
    );
  }
}
