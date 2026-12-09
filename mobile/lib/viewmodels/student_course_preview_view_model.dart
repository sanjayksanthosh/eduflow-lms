import '../models/models.dart';
import '../repos/student_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the student course preview screen: course preview fetch +
/// interest notification.
class StudentCoursePreviewViewModel extends BaseViewModel {
  StudentCoursePreviewViewModel({
    required this.repo,
    required this.courseId,
    this.initialCourse,
  });

  final StudentRepository repo;
  final String courseId;
  final Course? initialCourse;

  Course? course;
  bool sending = false;
  bool interestSent = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      course = await repo.coursePreview(courseId);
      error = null;
    } on Object {
      fail('Could not load this course. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();

  Future<String?> expressInterest() async {
    if (sending || interestSent) return null;
    sending = true;
    try {
      final result = await repo.expressCourseInterest(courseId);
      sending = false;
      interestSent = true;
      return result.message;
    } on Object {
      sending = false;
      fail('Could not send interest. Please try again.');
      return null;
    }
  }
}
