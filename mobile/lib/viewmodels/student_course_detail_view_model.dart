import '../models/models.dart';
import '../repos/student_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the read-only student course detail screen: course fetch +
/// express interest.
class StudentCourseDetailViewModel extends BaseViewModel {
  StudentCourseDetailViewModel({required this.repo, required this.courseId});

  final StudentRepository repo;
  final String courseId;

  Course? course;
  bool expressingInterest = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      course = await repo.course(courseId);
      error = null;
    } on Object {
      fail('Could not load this course. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();

  /// Resolves a lesson attachment / video URL against the API host.
  String mediaUrl(String url) => repo.mediaUrl(url);

  Future<String?> expressInterest() async {
    if (expressingInterest) return null;
    expressingInterest = true;
    try {
      final result = await repo.expressCourseInterest(courseId);
      expressingInterest = false;
      return result.message;
    } on Object {
      expressingInterest = false;
      fail('Could not send interest. Please try again.');
      return null;
    }
  }
}
