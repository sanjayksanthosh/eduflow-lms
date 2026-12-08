import '../models/models.dart';
import '../repos/mentor_repository.dart';
import 'base_view_model.dart';

/// ViewModel for the mentor assignment detail screen: assignment fetch + grade.
class MentorAssignmentDetailViewModel extends BaseViewModel {
  MentorAssignmentDetailViewModel({
    required this.repo,
    required this.assignment,
  });

  final MentorRepository repo;
  final Assignment assignment;

  Assignment? currentAssignment;
  bool saving = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      currentAssignment = await repo.assignment(assignment.id);
      error = null;
    } on Object {
      fail('Could not load this assignment. Please try again.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reload() => load();

  Future<bool> grade({
    required Submission submission,
    required int maxMarks,
    required String marksText,
    required String feedbackText,
  }) async {
    final marks = int.tryParse(marksText.trim());
    if (marks == null || marks < 0 || marks > maxMarks) {
      error = 'Enter marks between 0 and $maxMarks.';
      notifyListeners();
      return false;
    }
    saving = true;
    try {
      await repo.grade(assignment.id, submission.id, marks, feedbackText);
      error = null;
      return true;
    } on Object {
      fail('Could not save the grade. Please try again.');
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
