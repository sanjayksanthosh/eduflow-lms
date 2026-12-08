import '../models/models.dart';
import '../repos/mentor_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the mentor students list: report data + search query.
class MentorStudentsViewModel extends BaseViewModel {
  MentorStudentsViewModel(this.repo);

  final MentorRepository repo;

  MentorReport? report;
  String query = '';

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      report = await repo.report();
      error = null;
    } on Object {
      fail('Could not load your students. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  List<MentorStudent> get students {
    final source = report?.students ?? const <MentorStudent>[];
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return source;
    return source
        .where(
          (student) =>
              student.name.toLowerCase().contains(normalized) ||
              student.email.toLowerCase().contains(normalized) ||
              student.admissionNumber.toLowerCase().contains(normalized),
        )
        .toList();
  }
}
