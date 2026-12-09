import '../models/models.dart';
import '../repos/student_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the student course catalogue: course list, interest state
/// and pull-to-refresh reloads.
class StudentCoursesViewModel extends BaseViewModel {
  StudentCoursesViewModel(this.repo);

  final StudentRepository repo;

  List<Course> courses = const [];
  final Set<String> interestedCourses = <String>{};

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      courses = await repo.exploreCourses();
      error = null;
    } on Object {
      fail('Could not load the course catalogue. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();

  Future<String?> expressInterest(Course course) async {
    try {
      final result = await repo.expressCourseInterest(course.id);
      interestedCourses.add(course.id);
      return result.message;
    } on Object {
      fail('Could not send interest. Please try again.');
      return null;
    }
  }
}
