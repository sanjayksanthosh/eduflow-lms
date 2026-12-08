import '../core/api_client.dart';
import '../repos/admin_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the admin course content editor (modules + lessons).
class AdminCourseContentViewModel extends BaseViewModel {
  AdminCourseContentViewModel({
    required this.repo,
    required this.courseId,
  });

  final AdminRepository repo;
  final String courseId;

  Map<String, dynamic> data = const <String, dynamic>{};

  List<Map<String, dynamic>> get modules {
    final raw = data['modules'];
    if (raw is! List) return const <Map<String, dynamic>>[];
    return raw
        .whereType<Map>()
        .map((module) => Map<String, dynamic>.from(module))
        .toList();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      data = await repo.getCourseDetail(courseId);
      error = null;
    } on Object {
      fail('Could not load this course. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();

  Future<bool> addModule(String title, String? description) =>
      _run(() => repo.createModule(courseId, {
            'title': title,
            'description': description,
          }));

  Future<bool> updateModule(
    String moduleId,
    String title,
    String? description,
  ) =>
      _run(() => repo.updateModule(moduleId, {
            'title': title,
            'description': description,
          }));

  Future<bool> deleteModule(String moduleId) =>
      _run(() => repo.deleteModule(moduleId));

  Future<bool> addLesson(
    String moduleId, {
    required String title,
    required int duration,
    String? videoUrl,
  }) =>
      _run(() => repo.createLesson(moduleId, {
            'title': title,
            'duration': duration,
            'videoUrl': videoUrl,
          }));

  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      await load();
      return true;
    } on ApiException catch (exception) {
      error = exception.message;
      notifyListeners();
      return false;
    } on Object {
      fail('Could not save your changes. Please try again.');
      return false;
    }
  }
}
